import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/beranda/providers/beranda_providers.dart' show formatRupiah;
import '../features/donasi/providers/donasi_providers.dart';
import '../features/kas/domain/entities/cash_entity.dart';
import '../features/kas/providers/kas_providers.dart';
import '../theme/app_theme.dart';

class KetuaScreen extends ConsumerStatefulWidget {
  const KetuaScreen({super.key});

  @override
  ConsumerState<KetuaScreen> createState() => _KetuaScreenState();
}

class _KetuaScreenState extends ConsumerState<KetuaScreen> {
  // ---------------- Verifikasi Transaksi Kas ----------------

  Future<void> _verifyCash(CashTransaction t, bool verified) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (!canVerifyCash(user)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda tidak memiliki izin memverifikasi transaksi kas.'),
        ),
      );
      return;
    }
    final ok = await _confirmDialog(
      judul: verified ? 'Verifikasi Transaksi' : 'Tolak Transaksi',
      pesan: verified
          ? 'Verifikasi "${t.description}" (${formatRupiah(t.amount)})?'
          : 'Tolak "${t.description}" (${formatRupiah(t.amount)})?',
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(cashRepositoryProvider).setVerificationStatus(
            t.id,
            status: verified ? 'verified' : 'rejected',
            verifiedBy: user?.uid ?? '',
          );
      ref.invalidate(cashListProvider);
      ref.invalidate(cashSummaryProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            verified
                ? 'Transaksi kas diverifikasi.'
                : 'Transaksi kas ditolak.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthController.errorMessage(e))),
      );
    }
  }

  // ---------------- Verifikasi Donasi ----------------

  Future<void> _verifyDonation(
    String donationId,
    String programId,
    double amount,
    bool verified,
  ) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (!canVerifyDonation(user)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda tidak memiliki izin memverifikasi donasi.'),
        ),
      );
      return;
    }
    final ok = await _confirmDialog(
      judul: verified ? 'Verifikasi Donasi' : 'Tolak Donasi',
      pesan: verified
          ? 'Verifikasi donasi sebesar ${formatRupiah(amount)}?'
          : 'Tolak donasi sebesar ${formatRupiah(amount)}?',
    );
    if (!ok || !mounted) return;
    try {
      if (verified) {
        await ref.read(donationRepositoryProvider).verifyDonation(
              donationId: donationId,
              programId: programId,
              amount: amount,
            );
      } else {
        await ref.read(donationRepositoryProvider).rejectDonation(donationId);
      }
      ref.invalidate(donationsByProgramProvider(''));
      ref.invalidate(donationProgramsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            verified ? 'Donasi diverifikasi.' : 'Donasi ditolak.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthController.errorMessage(e))),
      );
    }
  }

  Future<bool> _confirmDialog({
    required String judul,
    required String pesan,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul, style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(pesan, style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Batal', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emeraldPrimary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Ya', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(authStateProvider).valueOrNull;

    final summary = ref.watch(cashSummaryProvider);
    final programsAsync = ref.watch(donationProgramsProvider);
    final agendaAsync = ref.watch(agendaListProvider);
    final cashAsync = ref.watch(cashListProvider);
    final donationsAsync = ref.watch(donationsByProgramProvider(''));

    final programs = programsAsync.valueOrNull ?? const [];
    final agenda = agendaAsync.valueOrNull ?? const [];
    final cash = cashAsync.valueOrNull ?? const [];
    final donations = donationsAsync.valueOrNull ?? const [];

    final pendingCash = cash.where((t) => t.isPending).toList();
    final pendingDonations =
        donations.where((d) => d.isPending).toList();

    final saldoText = summary.maybeWhen(
      data: (s) => formatRupiah(s.balance),
      orElse: () => '...',
    );
    final programAktif = programs.where((p) => p.isActive).length;
    final now = DateTime.now();
    final agendaMendatang =
        agenda.where((a) => a.startDate.isAfter(now)).length;
    final menunggu = pendingCash.length + pendingDonations.length;

    final kpis = [
      ('Saldo Kas', saldoText, Icons.account_balance_wallet_rounded,
          AppColors.emeraldPrimary),
      ('Program Donasi Aktif', '$programAktif', Icons.volunteer_activism_rounded,
          AppColors.goldLuxury),
      ('Agenda Mendatang', '$agendaMendatang', Icons.event_rounded,
          AppColors.success),
      ('Menunggu Verifikasi', '$menunggu', Icons.pending_actions_rounded,
          AppColors.warning),
    ];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(cashSummaryProvider);
          ref.invalidate(cashListProvider);
          ref.invalidate(donationsByProgramProvider(''));
          ref.invalidate(donationProgramsProvider);
          ref.invalidate(agendaListProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(32)),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Panel Ketua & Pengurus',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Eksekutif Majelis',
                              style: GoogleFonts.inter(
                                color: AppColors.goldSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RINGKASAN EKSEKUTIF MAJELIS',
                          style: GoogleFonts.inter(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kendali Kegiatan, Kas & Persetujuan',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // KPI 2 Kolom
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: kpis.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (context, index) {
                      final (label, value, icon, color) = kpis[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? Colors.white70
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Icon(icon, color: color, size: 22),
                                ],
                              ),
                              Text(
                                value,
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Verifikasi keanggotaan & pengaturan peran
                  Card(
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        onTap: () => context.push('/manajemen-user'),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.goldLuxury.withValues(alpha: 0.15),
                          child: const Icon(
                            Icons.manage_accounts_rounded,
                            color: AppColors.goldLuxury,
                          ),
                        ),
                        title: Text(
                          'Verifikasi & Peran Jamaah',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Setujui pendaftar, ubah peran pengurus/ketua',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark
                              ? Colors.white60
                              : AppColors.textSecondary,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Menu administrasi: pintu ke semua layar kelola
                  Text(
                    'Administrasi Majelis',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 3.4,
                    children: [
                      const _AdminMenu(
                        label: 'Agenda & Kegiatan',
                        icon: Icons.event_note_rounded,
                        route: '/agenda',
                        color: Colors.teal,
                      ),
                      const _AdminMenu(
                        label: 'Pengumuman',
                        icon: Icons.campaign_rounded,
                        route: '/pengumuman',
                        color: Colors.orange,
                      ),
                      const _AdminMenu(
                        label: 'Galeri Foto',
                        icon: Icons.photo_library_rounded,
                        route: '/galeri',
                        color: Colors.purple,
                      ),
                      const _AdminMenu(
                        label: 'Kas & Donasi',
                        icon: Icons.account_balance_wallet_rounded,
                        route: '/kas-donasi',
                        color: AppColors.goldLuxury,
                      ),
                      const _AdminMenu(
                        label: 'Data Jamaah',
                        icon: Icons.groups_rounded,
                        route: '/jamaah',
                        color: Colors.teal,
                      ),
                      const _AdminMenu(
                        label: 'Inventaris',
                        icon: Icons.inventory_2_rounded,
                        route: '/inventaris',
                        color: Colors.indigo,
                      ),
                      const _AdminMenu(
                        label: 'Laporan Keuangan',
                        icon: Icons.bar_chart_rounded,
                        route: '/laporan',
                        color: Colors.lightBlue,
                      ),
                      const _AdminMenu(
                        label: 'Pustaka Hadits',
                        icon: Icons.menu_book_rounded,
                        route: '/hadits',
                        color: Colors.brown,
                      ),
                      const _AdminMenu(
                        label: 'Struktur Organisasi',
                        icon: Icons.account_tree_rounded,
                        route: '/struktur',
                        color: AppColors.emeraldPrimary,
                      ),
                      // Panel Super Admin hanya untuk super admin.
                      if (user?.role == UserRole.superAdmin)
                        const _AdminMenu(
                          label: 'Panel Super Admin',
                          icon: Icons.tune_rounded,
                          route: '/super-admin',
                          color: Colors.blueGrey,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Approval Center
                  Text(
                    'Approval Center',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // (a) Transaksi Kas Menunggu
                  _sectionTitle('Transaksi Kas Menunggu', pendingCash.length),
                  const SizedBox(height: 10),
                  ...pendingCash.map((t) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldPrimary.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      CashTransaction.labelOfType(t.transactionType),
                                      style: GoogleFonts.inter(
                                        color: AppColors.emeraldPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    CashTransaction.labelOfStatus(t.verificationStatus),
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldLuxury,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                t.description.isEmpty
                                    ? '(Tanpa deskripsi)'
                                    : t.description,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formatRupiah(t.amount)} • '
                                '${t.transactionDate.toLocal().day}/'
                                '${t.transactionDate.toLocal().month}/'
                                '${t.transactionDate.toLocal().year}',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.white70
                                      : AppColors.textSecondary,
                                ),
                              ),
                              if (canVerifyCash(user)) ...[
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.emeraldPrimary,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        onPressed: () => _verifyCash(t, true),
                                        child: Text(
                                          'Verifikasi',
                                          style: GoogleFonts.inter(
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: AppColors.goldLuxury.withValues(
                                              alpha: 0.8,
                                            ),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        onPressed: () => _verifyCash(t, false),
                                        child: Text(
                                          'Tolak',
                                          style: GoogleFonts.inter(
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 8),

                  // (b) Donasi Menunggu
                  _sectionTitle('Donasi Menunggu', pendingDonations.length),
                  const SizedBox(height: 10),
                  ...pendingDonations.map((d) {
                    final programTitle = programs
                        .where((p) => p.id == d.programId)
                        .map((p) => p.title)
                        .firstOrNull;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.goldLuxury.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Donasi',
                                      style: GoogleFonts.inter(
                                        color: AppColors.goldLuxury,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Menunggu',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldLuxury,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                d.donorName.isEmpty ? '(Tanpa nama donor)' : d.donorName,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${programTitle ?? 'Program Donasi'} • ${formatRupiah(d.amount)}',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.white70
                                      : AppColors.textSecondary,
                                ),
                              ),
                              if (canVerifyDonation(user)) ...[
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.emeraldPrimary,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        onPressed: () => _verifyDonation(
                                            d.id, d.programId, d.amount, true),
                                        child: Text(
                                          'Verifikasi',
                                          style: GoogleFonts.inter(
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: AppColors.goldLuxury.withValues(
                                              alpha: 0.8,
                                            ),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        onPressed: () => _verifyDonation(
                                            d.id, d.programId, d.amount, false),
                                        child: Text(
                                          'Tolak',
                                          style: GoogleFonts.inter(
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // Kosong
                  if (pendingCash.isEmpty && pendingDonations.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                            size: 44,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tidak ada yang menunggu verifikasi',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: GoogleFonts.inter(
              color: AppColors.emeraldPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu menu administrasi di Panel Ketua & Pengurus.
class _AdminMenu extends StatelessWidget {
  const _AdminMenu({
    required this.label,
    required this.icon,
    required this.route,
    required this.color,
  });

  final String label;
  final IconData icon;
  final String route;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
