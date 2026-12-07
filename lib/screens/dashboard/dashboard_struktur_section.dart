// ============================================================================
// DASHBOARD STRUKTUR SECTION — Ringkasan Pimpinan Majelis untuk Warga/Jamaah
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../features/beranda/providers/beranda_providers.dart';
import '../../features/struktur/domain/entities/organization_member_entity.dart';
import '../../theme/app_theme.dart';

class DashboardStrukturSection extends ConsumerWidget {
  const DashboardStrukturSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final membersAsync = ref.watch(organizationMembersProvider);
    final members = membersAsync.valueOrNull ?? const [];

    // Ambil pengurus inti (Ketua, Sekretaris, Bendahara) jika ada
    final ketua = members.firstWhere(
      (m) => m.position.toLowerCase().contains('ketua'),
      orElse: () => members.isNotEmpty
          ? members.first
          : const OrganizationMember(
              id: '',
              name: 'Ustadzah Hj. Khadijah',
              position: 'Ketua Majelis',
              photoUrl: '',
              period: '2025 - 2028',
              sortingOrder: 1,
              category: 'Inti',
            ),
    );
    final sekretaris = members.firstWhere(
      (m) => m.position.toLowerCase().contains('sekretaris'),
      orElse: () => members.length > 1
          ? members[1]
          : const OrganizationMember(
              id: '',
              name: 'Ibu Nurul Hidayah, S.Pd',
              position: 'Sekretaris Utama',
              photoUrl: '',
              period: '2025 - 2028',
              sortingOrder: 2,
              category: 'Inti',
            ),
    );
    final bendahara = members.firstWhere(
      (m) => m.position.toLowerCase().contains('bendahara'),
      orElse: () => members.length > 2
          ? members[2]
          : const OrganizationMember(
              id: '',
              name: 'Ibu Hj. Fatimah Zahra',
              position: 'Bendahara Kas',
              photoUrl: '',
              period: '2025 - 2028',
              sortingOrder: 3,
              category: 'Inti',
            ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.goldLuxury.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.account_tree_rounded, size: 16, color: AppColors.goldLuxury),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pimpinan & Pengurus Majelis',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => context.push('/struktur'),
                child: Text(
                  'Lihat Semua',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _CoreLeaderTile(
                  name: ketua.name,
                  position: 'Ketua Majelis',
                  color: AppColors.goldLuxury,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _CoreLeaderTile(
                  name: sekretaris.name,
                  position: 'Sekretaris',
                  color: AppColors.emeraldPrimary,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _CoreLeaderTile(
                  name: bendahara.name,
                  position: 'Bendahara',
                  color: Colors.teal,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoreLeaderTile extends StatelessWidget {
  const _CoreLeaderTile({
    required this.name,
    required this.position,
    required this.color,
    required this.isDark,
  });

  final String name;
  final String position;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              position,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
