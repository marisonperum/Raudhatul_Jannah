// ============================================================================
// DASHBOARD — SECTION: TUGAS PENDING PENGURUS (Pending Alert Card - Premium Islami)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/agenda/providers/agenda_providers.dart' show canManageContent;
import '../../features/auth/providers/auth_providers.dart';
import '../../features/donasi/providers/donasi_providers.dart';
import '../../features/kas/providers/kas_providers.dart';
import '../../features/manajemen_user/providers/manajemen_user_providers.dart';
import '../../theme/app_theme.dart';

class DashboardPendingTasksSection extends ConsumerWidget {
  const DashboardPendingTasksSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;

    // Hanya tampilkan jika user adalah Pengurus / Ketua / Super Admin
    if (!canManageContent(user)) {
      return const SizedBox.shrink();
    }

    final usersList = ref.watch(userListProvider).valueOrNull ?? const [];
    final pendingUsers = usersList.where((u) => u.isPending).length;

    final cashList = ref.watch(cashListProvider).valueOrNull ?? const [];
    final pendingCash = cashList.where((t) => t.isPending).length;

    final donationList =
        ref.watch(donationsByProgramProvider('')).valueOrNull ?? const [];
    final pendingDonations = donationList.where((d) => d.isPending).length;

    final totalPending = pendingUsers + pendingCash + pendingDonations;

    if (totalPending == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.emeraldDark,
            AppColors.emeraldPrimary,
            Color(0xFF115E59),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.goldLuxury.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldPrimary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.goldLuxury.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.goldSoft.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Icon(
                    Icons.pending_actions_rounded,
                    color: AppColors.goldSoft,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'TUGAS VERIFIKASI PENGURUS',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.goldSoft,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goldLuxury,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$totalPending MENUNGGU',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.emeraldDark,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              'Terdapat data baru yang memerlukan persetujuan verifikasi Anda:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),

            // Chips Kategori Pending
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (pendingUsers > 0)
                  InkWell(
                    onTap: () => context.push('/manajemen-user'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.goldSoft.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_add_rounded,
                              size: 16, color: AppColors.goldSoft),
                          const SizedBox(width: 6),
                          Text(
                            '$pendingUsers User Baru',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              size: 16, color: AppColors.goldSoft),
                        ],
                      ),
                    ),
                  ),
                if (pendingCash > 0)
                  InkWell(
                    onTap: () => context.push('/kas-donasi'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.goldSoft.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.account_balance_wallet_rounded,
                              size: 16, color: AppColors.goldSoft),
                          const SizedBox(width: 6),
                          Text(
                            '$pendingCash Transaksi Kas',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              size: 16, color: AppColors.goldSoft),
                        ],
                      ),
                    ),
                  ),
                if (pendingDonations > 0)
                  InkWell(
                    onTap: () => context.push('/kas-donasi'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.goldSoft.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.volunteer_activism_rounded,
                              size: 16, color: AppColors.goldSoft),
                          const SizedBox(width: 6),
                          Text(
                            '$pendingDonations Bukti Donasi',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              size: 16, color: AppColors.goldSoft),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Button ke Panel Pengurus / Ketua (Gold Gradient Button)
            Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.goldSoft,
                    AppColors.goldLuxury,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldLuxury.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => context.push('/ketua'),
                icon: const Icon(Icons.verified_user_rounded,
                    size: 18, color: AppColors.emeraldDark),
                label: Text(
                  'Buka Panel Verifikasi',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
