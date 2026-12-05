// ============================================================================
// DASHBOARD — SECTION 1: HEADER ISLAMI PREMIUM
// (tanggal berjalan + alamat profil majelis, jadwal imsakiyah & sholat,
//  tema & logout, kartu profil dengan tombol mode administrator)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/beranda/providers/beranda_providers.dart';
import '../../main.dart';
import '../../theme/app_theme.dart';
import '../../widgets/majelis_logo_widget.dart';
import 'dashboard_prayer_times_card.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final profile = ref.watch(majelisProfileProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final todayLabel = DateFormat('EEEE, dd MMMM yyyy', 'id_ID')
        .format(DateTime.now());
    final address = profile?.address ?? '';
    final dateLabel =
        address.isEmpty ? todayLabel : '$todayLabel • $address';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 46, 18, 24),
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
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Date & Hijri & Control Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.goldLuxury.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.goldLuxury, size: 12),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          dateLabel,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Ganti Tema',
                    onPressed: () {
                      ref.read(themeModeProvider.notifier).state =
                          isDark ? ThemeMode.light : ThemeMode.dark;
                    },
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: AppColors.goldSoft,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Keluar Portal',
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Keluar dari Akun?'),
                          content: const Text(
                            'Anda perlu login kembali untuk mengakses aplikasi.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext, true),
                              child: const Text(
                                'Keluar',
                                style: TextStyle(color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true) return;
                      await ref.read(authStateProvider.notifier).logout();
                      if (context.mounted) context.go('/login');
                    },
                    icon: const Icon(Icons.logout_rounded,
                        color: Colors.white, size: 20),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Jadwal Imsakiyah & Sholat Card
          const DashboardPrayerTimesCard(),
          const SizedBox(height: 14),

          // Profile Card (Foto, Nama, Role, Salam)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.goldLuxury.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const MajelisLogoWidget(
                  size: 52,
                  backgroundColor: Colors.white,
                  borderColor: AppColors.goldLuxury,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ASSALAMU'ALAIKUM,",
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.goldSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.name ?? 'Jamaah',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.goldLuxury,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Role: ${user?.displayRole ?? 'Jamaah'}',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.black87,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Tombol Mode Administrator — hanya pengurus/ketua/super admin.
                if (user != null && user.role != UserRole.jamaah)
                  IconButton(
                    tooltip: 'Masuk Mode Administrator',
                    onPressed: () => context.push(adminHomeFor(user)),
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.goldLuxury),
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                    ),
                    icon: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.goldSoft,
                      size: 26,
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
