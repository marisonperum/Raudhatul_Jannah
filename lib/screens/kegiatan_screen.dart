import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/error/failure.dart';
import '../features/agenda/domain/entities/agenda_entity.dart';
import '../features/agenda/domain/entities/event_registration_entity.dart';
import '../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../features/agenda/providers/event_registration_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';

class KegiatanScreen extends ConsumerStatefulWidget {
  const KegiatanScreen({super.key});

  @override
  ConsumerState<KegiatanScreen> createState() => _KegiatanScreenState();
}

class _KegiatanScreenState extends ConsumerState<KegiatanScreen> {
  /// Kategori sesuai nilai kolom `category` pada koleksi events.
  /// Kajian digabung di sini (satu layar untuk semua agenda).
  static const List<String> _categoryValues = [
    'Semua',
    'kajian',
    'rapat',
    'bakti_sosial',
    'santunan',
    'qurban',
    'lainnya',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';

  /// Mode urutan: 'posting' = terbaru diposting (default),
  /// 'mulai' = berdasarkan waktu mulai (terdekat lebih dulu).
  String _sortBy = 'posting';

  /// Event yang sedang diproses (tombol dalam status menunggu).
  String? _busyEventId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const List<String> _weekdayNames = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Ahad',
  ];

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${_weekdayNames[local.weekday - 1]}, ${local.day} ${_monthNames[local.month - 1]} ${local.year}';
  }

  /// Pembanding sesuai mode urutan yang dipilih.
  int _compareEvents(AgendaEvent a, AgendaEvent b) {
    if (_sortBy == 'posting') {
      return b.createdAt.compareTo(a.createdAt);
    }
    // Mode 'mulai': mendatang dulu (terdekat di atas),
    // lalu yang sudah lewat dari yang paling baru selesai.
    final now = DateTime.now().toUtc();
    final aStart = a.startDate.toUtc();
    final bStart = b.startDate.toUtc();
    final aUp = aStart.isAfter(now);
    final bUp = bStart.isAfter(now);
    if (aUp != bUp) return aUp ? -1 : 1;
    return aUp
        ? aStart.compareTo(bStart)
        : bStart.compareTo(aStart);
  }

  String _sortLabel(String mode) =>
      mode == 'posting' ? 'Terbaru Diposting' : 'Waktu Mulai';

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatWaktu(AgendaEvent event) {
    final start = event.startDate.toLocal();
    final end = event.endDate.toLocal();
    final sameDay =
        start.year == end.year && start.month == end.month && start.day == end.day;
    if (end.isAfter(start) && sameDay) {
      return '${_formatTime(start)} - ${_formatTime(end)}';
    }
    return _formatTime(start);
  }

  @override
  Widget build(BuildContext context) {
    final kegiatanAsync = ref.watch(kegiatanListProvider);
    final allEvents = kegiatanAsync.valueOrNull ?? const <AgendaEvent>[];

    final filteredList = allEvents.where((event) {
      final matchesCategory =
          _selectedCategory == 'Semua' || event.category == _selectedCategory;
      final query = _searchController.text.toLowerCase();
      final matchesSearch = event.title.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList()
      ..sort(_compareEvents);

    return Scaffold(
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      body: Column(
        children: [
          // Seamless Emerald-Gold Gradient Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.emeraldDark,
                  AppColors.emeraldPrimary,
                  AppColors.greenSecondary,
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => smartBack(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kegiatan & Pengajian',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        '${filteredList.length} Agenda',
                        style: GoogleFonts.inter(
                          color: AppColors.goldSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Urutkan',
                      icon: const Icon(Icons.swap_vert_rounded,
                          color: Colors.white, size: 22),
                      onSelected: (mode) => setState(() => _sortBy = mode),
                      itemBuilder: (menuContext) => [
                        for (final mode in const ['posting', 'mulai'])
                          PopupMenuItem(
                            value: mode,
                            child: Row(
                              children: [
                                Icon(
                                  _sortBy == mode
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  size: 18,
                                  color: AppColors.emeraldPrimary,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _sortLabel(mode),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: _sortBy == mode
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Cari kegiatan, deskripsi, atau lokasi...',
                    hintStyle: GoogleFonts.inter(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.goldLuxury),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.goldLuxury),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categoryValues.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      final label =
                          cat == 'Semua' ? cat : AgendaCategory.labelOf(cat);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.goldLuxury,
                          backgroundColor: Colors.black.withValues(alpha: 0.25),
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.black87 : Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected ? AppColors.goldLuxury : Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          onSelected: (selected) {
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List of Activities
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: _buildBody(kegiatanAsync, allEvents, filteredList),
            ),
          ),
        ],
      ),
    );
  }

  /// Tarik-untuk-memuat: segarkan daftar agenda, agenda terdekat,
  /// kajian, dan status pendaftaran milik user.
  Future<void> _refresh() async {
    invalidateEventCaches(ref);
    ref.invalidate(myEventRegistrationsProvider);
    await ref.read(kegiatanListProvider.future);
  }

  /// Membungkus konten non-daftar (error/kosong) dalam scrollable agar
  /// RefreshIndicator tetap bisa ditarik.
  Widget _scrollableCenter(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Center(child: child),
        ),
      ),
    );
  }

  /// Mendaftar / membatalkan pendaftaran ke [event] via Appwrite.
  /// Pengunjung yang belum login diarahkan ke halaman login.
  Future<void> _toggleRegistration(
    AgendaEvent event,
    EventRegistration? registration,
  ) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Masuk terlebih dahulu untuk mendaftar kegiatan.'),
          action: SnackBarAction(
            label: 'Masuk',
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }

    setState(() => _busyEventId = event.id);
    try {
      if (registration != null) {
        await cancelEventRegistration(ref, registration.id);
      } else {
        await registerToEvent(ref, event.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            registration != null
                ? 'Pendaftaran ${event.title} dibatalkan.'
                : 'Berhasil mendaftar ke ${event.title}!',
          ),
        ),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _busyEventId = null);
    }
  }

  Widget _buildBody(
    AsyncValue<List<AgendaEvent>> kegiatanAsync,
    List<AgendaEvent> allEvents,
    List<AgendaEvent> filteredList,
  ) {
    final myRegistrations =
        ref.watch(myEventRegistrationsProvider).valueOrNull ?? const {};
    if (kegiatanAsync.isLoading && allEvents.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (kegiatanAsync.hasError && allEvents.isEmpty) {
      final error = kegiatanAsync.error;
      final message = error is Failure
          ? error.message
          : 'Gagal memuat daftar kegiatan.';
      return _scrollableCenter(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(kegiatanListProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emeraldPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Coba Lagi',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredList.isEmpty) {
      final isEmptyData = allEvents.isEmpty;
      return _scrollableCenter(
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_busy_rounded, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              isEmptyData
                  ? 'Belum ada kegiatan yang dipublikasikan'
                  : 'Tidak ada kegiatan ditemukan',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final event = filteredList[index];
        final registration = myRegistrations[event.id];
        final isRegistered = registration != null;
        final isBusy = _busyEventId == event.id;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          AgendaCategory.labelOf(event.category),
                          style: GoogleFonts.inter(
                            color: AppColors.emeraldPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.goldLuxury.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          event.isUpcoming ? 'Akan Datang' : 'Selesai',
                          style: GoogleFonts.inter(
                            color: AppColors.goldLuxury,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    event.title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.goldLuxury),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _formatDate(event.startDate),
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.access_time_rounded, size: 16, color: AppColors.goldLuxury),
                      const SizedBox(width: 8),
                      Text(_formatWaktu(event), style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          event.location,
                          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.description_rounded, size: 16, color: AppColors.emeraldPrimary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            event.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.emeraldPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegistered ? AppColors.greenSecondary : AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      // Pengunjung belum login diminta masuk dulu; kegiatan
                      // yang sudah lewat tidak menerima pendaftaran.
                      onPressed: isBusy
                          ? null
                          : !event.isUpcoming
                              ? null
                              : () => _toggleRegistration(event, registration),
                      icon: isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isRegistered ? Icons.check_circle_rounded : Icons.event_available_rounded,
                              size: 18,
                            ),
                      label: Text(
                        !event.isUpcoming
                            ? 'Kegiatan Sudah Berakhir'
                            : isRegistered
                                ? 'Terdaftar (Batalkan)'
                                : 'Hadir / Daftar Kegiatan',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
