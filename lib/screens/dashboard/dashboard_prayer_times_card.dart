import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';

class PrayerTimesEntity {
  final String imsak;
  final String subuh;
  final String dzuhur;
  final String ashar;
  final String maghrib;
  final String isya;
  final String locationName;

  const PrayerTimesEntity({
    required this.imsak,
    required this.subuh,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
    required this.locationName,
  });

  List<(String, String)> get list => [
        ('Imsak', imsak),
        ('Subuh', subuh),
        ('Dzuhur', dzuhur),
        ('Ashar', ashar),
        ('Maghrib', maghrib),
        ('Isya', isya),
      ];

  /// Menentukan nama waktu sholat terdekat yang akan datang berdasarkan jam saat ini.
  String getNextPrayerName() {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    for (final (name, timeStr) in list) {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        final h = int.tryParse(parts[0]) ?? 0;
        final m = int.tryParse(parts[1]) ?? 0;
        final prayerMinutes = h * 60 + m;
        if (prayerMinutes > currentMinutes) {
          return name;
        }
      }
    }
    // Jika waktu saat ini sudah melewati Isya, sholat berikutnya adalah Imsak besok
    return 'Imsak';
  }
}

final prayerTimesProvider = FutureProvider.autoDispose<PrayerTimesEntity>((ref) async {
  double? lat;
  double? lng;
  String locationName = 'Waktu Lokal';

  // 1. Coba ambil koordinat via Geolocator
  try {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (serviceEnabled) {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
        lat = position.latitude;
        lng = position.longitude;
        locationName = 'GPS Aktif';
      }
    }
  } catch (_) {
    // Apabila GPS belum siap / error
  }

  // 2. Tentukan URI API AlAdhan
  Uri url;
  if (lat != null && lng != null) {
    url = Uri.parse('https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lng&method=5');
  } else {
    locationName = 'Jakarta (Default)';
    url = Uri.parse('https://api.aladhan.com/v1/timingsByCity?city=Jakarta&country=Indonesia&method=5');
  }

  final res = await http.get(url);
  if (res.statusCode == 200) {
    final data = jsonDecode(res.body);
    final timings = data['data']['timings'];
    return PrayerTimesEntity(
      imsak: (timings['Imsak'] as String).substring(0, 5),
      subuh: (timings['Fajr'] as String).substring(0, 5),
      dzuhur: (timings['Dhuhr'] as String).substring(0, 5),
      ashar: (timings['Asr'] as String).substring(0, 5),
      maghrib: (timings['Maghrib'] as String).substring(0, 5),
      isya: (timings['Isha'] as String).substring(0, 5),
      locationName: locationName,
    );
  } else {
    throw Exception('Gagal memuat jadwal sholat');
  }
});

class DashboardPrayerTimesCard extends ConsumerStatefulWidget {
  const DashboardPrayerTimesCard({super.key});

  @override
  ConsumerState<DashboardPrayerTimesCard> createState() => _DashboardPrayerTimesCardState();
}

class _DashboardPrayerTimesCardState extends ConsumerState<DashboardPrayerTimesCard> {
  Timer? _timer;
  String? _lastNotifiedPrayer;

  @override
  void initState() {
    super.initState();
    _startPrayerChecker();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startPrayerChecker() {
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      final prayerAsync = ref.read(prayerTimesProvider);
      prayerAsync.whenData((times) {
        final now = DateTime.now();
        final currentTime = DateFormat('HH:mm').format(now);

        final map = {
          'Subuh': times.subuh,
          'Dzuhur': times.dzuhur,
          'Ashar': times.ashar,
          'Maghrib': times.maghrib,
          'Isya': times.isya,
        };

        map.forEach((name, time) {
          if (currentTime == time && _lastNotifiedPrayer != '$name-$time') {
            _lastNotifiedPrayer = '$name-$time';
            _showPrayerNotification(name, time, times.locationName);
          }
        });
      });
    });
  }

  void _showPrayerNotification(String prayerName, String time, String location) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.access_time_filled_rounded, color: AppColors.goldLuxury),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Waktu Sholat $prayerName Telah Tiba ($time - $location)',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  Text(
                    'Mari segera menunaikan ibadah sholat.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.emeraldDark,
        duration: const Duration(seconds: 8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prayerAsync = ref.watch(prayerTimesProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.goldLuxury.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time_filled_rounded,
                      color: AppColors.goldLuxury, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    'Jadwal Imsakiyah & Sholat',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.goldSoft,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              prayerAsync.maybeWhen(
                data: (times) => Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.goldLuxury, size: 11),
                    const SizedBox(width: 3),
                    Text(
                      times.locationName,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                orElse: () => Text(
                  'Mendapatkan Lokasi...',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          prayerAsync.when(
            data: (times) {
              final nextPrayer = times.getNextPrayerName();

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: times.list.map((item) {
                    final (name, time) = item;
                    final isNext = name == nextPrayer;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: isNext
                              ? AppColors.goldLuxury.withValues(alpha: 0.25)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isNext ? AppColors.goldLuxury : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isNext) ...[
                                  const Icon(Icons.star_rounded, color: AppColors.goldLuxury, size: 9),
                                  const SizedBox(width: 2),
                                ],
                                Text(
                                  name,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: isNext ? AppColors.goldSoft : Colors.white70,
                                    fontSize: 10,
                                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              time,
                              style: GoogleFonts.poppins(
                                color: isNext ? AppColors.goldSoft : Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
            loading: () => const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.goldLuxury,
                ),
              ),
            ),
            error: (_, __) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gagal memuat lokasi GPS',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.amber.shade200,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                InkWell(
                  onTap: () => ref.invalidate(prayerTimesProvider),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.goldLuxury,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Coba Lagi',
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
