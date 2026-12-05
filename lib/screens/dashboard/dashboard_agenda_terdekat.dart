// ============================================================================
// DASHBOARD — SECTION 3: AGENDA TERDEKAT (Card Besar)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../features/beranda/domain/entities/beranda_entities.dart';
import '../../theme/app_theme.dart';

class DashboardAgendaTerdekat extends StatelessWidget {
  const DashboardAgendaTerdekat({
    super.key,
    required this.event,
    required this.openRoute,
  });

  final BerandaEvent? event;

  /// Tujuan saat kartu ditekan: /agenda untuk pengurus ke atas,
  /// /kegiatan untuk jamaah dan pengunjung publik.
  final String openRoute;

  @override
  Widget build(BuildContext context) {
    if (event == null) return const SizedBox.shrink();

    return Card(
      color: AppColors.emeraldPrimary,
      child: InkWell(
        onTap: () => context.push(openRoute),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.goldLuxury,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'AGENDA TERDEKAT • MENDATANG',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.black87,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white70, size: 14),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                event!.title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: AppColors.goldSoft, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('EEEE, dd MMM yyyy', 'id_ID')
                            .format(event!.startDate.toLocal()),
                        style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time_rounded,
                          color: AppColors.goldSoft, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        '${DateFormat('HH:mm').format(event!.startDate.toLocal())} - ${DateFormat('HH:mm').format(event!.endDate.toLocal())} WIB',
                        style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      color: Colors.white70, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      event!.location,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
