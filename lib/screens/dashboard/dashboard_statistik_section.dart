// ============================================================================
// DASHBOARD — SECTION 7: STATISTIK MAJELIS (4 Card Kecil Grid 2x2)
// Hitungan nyata dari provider jamaah, kegiatan, kajian, dan galeri.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../../features/galeri/providers/galeri_providers.dart';
import '../../features/jamaah/providers/jamaah_providers.dart';
import '../../theme/app_theme.dart';

class DashboardStatistikSection extends ConsumerWidget {
  const DashboardStatistikSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jamaahList = ref.watch(jamaahListProvider).valueOrNull;
    final jamaahCount = jamaahList?.where((j) => !j.isHidden).length;
    final kegiatanCount = ref.watch(kegiatanListProvider).valueOrNull?.length;
    final kajianCount = ref.watch(kajianListProvider).valueOrNull?.length;
    final galeriCount = ref.watch(galleryListProvider).valueOrNull?.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Statistik Majelis',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: [
            _StatCard(
              label: 'Total Jamaah',
              value: jamaahCount != null ? '$jamaahCount Jamaah' : '…',
              icon: Icons.groups_rounded,
              iconColor: AppColors.emeraldPrimary,
              borderColor: AppColors.emeraldPrimary.withValues(alpha: 0.2),
            ),
            _StatCard(
              label: 'Total Kegiatan',
              value: kegiatanCount != null ? '$kegiatanCount Kegiatan' : '…',
              icon: Icons.event_available_rounded,
              iconColor: Colors.teal,
              borderColor: Colors.teal.withValues(alpha: 0.2),
            ),
            _StatCard(
              label: 'Total Kajian',
              value: kajianCount != null ? '$kajianCount Kajian' : '…',
              icon: Icons.menu_book_rounded,
              iconColor: Colors.amber,
              borderColor: Colors.amber.withValues(alpha: 0.3),
            ),
            _StatCard(
              label: 'Foto Galeri',
              value: galeriCount != null ? '$galeriCount Foto' : '…',
              icon: Icons.collections_rounded,
              iconColor: Colors.purple,
              borderColor: Colors.purple.withValues(alpha: 0.2),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                Icon(icon, color: iconColor, size: 18),
              ],
            ),
            const SizedBox(height: 6),
            Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
