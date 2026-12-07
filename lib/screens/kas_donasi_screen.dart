// ============================================================================
// LAYAR KAS MAJELIS & DONASI — terhubung Appwrite (cash_transactions,
// donation_programs, donations)
// ============================================================================
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_config.dart';
import '../core/services/orphan_protection_service.dart';
import '../features/agenda/providers/agenda_providers.dart' show canManageContent;
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart' show formatRupiah;
import '../features/donasi/domain/entities/donation_entities.dart';
import '../features/donasi/pages/donation_export_bottom_sheet.dart';
import '../features/donasi/pages/donation_form_page.dart';
import '../features/donasi/pages/donation_program_form_page.dart';
import '../features/donasi/providers/donasi_providers.dart';
import '../features/kas/domain/entities/cash_entity.dart';
import '../features/kas/pages/kas_export_bottom_sheet.dart';
import '../features/kas/pages/kas_form_page.dart';
import '../features/kas/providers/kas_providers.dart';
import '../services/cloudinary_service.dart';
import '../theme/app_theme.dart';

/// URL foto bukti transfer (publicId Cloudinary atau URL penuh).
String urlBuktiDonasi(String image, {int width = 1200}) {
  if (image.startsWith('http')) return image;
  return CloudinaryService.optimizedUrl(image, width: width);
}

// ----------------------------------------------------------------------------
// Data arus kas bulanan (4 bulan terakhir) untuk grafik, dari transaksi
// terverifikasi.
// ----------------------------------------------------------------------------
class _MonthlyCash {
  final String label;
  double income;
  double expense;

  _MonthlyCash({
    required this.label,
    required this.income,
    required this.expense,
  });
}

const List<String> _monthLabels = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

final _monthlyCashProvider =
    FutureProvider.autoDispose<List<_MonthlyCash>>((ref) async {
  final all = await ref
      .watch(cashRepositoryProvider)
      .getTransactions(verificationStatus: 'verified');
  final now = DateTime.now();
  final months = <String, _MonthlyCash>{};
  for (var i = 3; i >= 0; i--) {
    final d = DateTime(now.year, now.month - i);
    months['${d.year}-${d.month}'] =
        _MonthlyCash(label: _monthLabels[d.month - 1], income: 0, expense: 0);
  }
  for (final t in all) {
    final local = t.transactionDate.toLocal();
    final month = months['${local.year}-${local.month}'];
    if (month != null) {
      if (t.isIncome) {
        month.income += t.amount;
      } else {
        month.expense += t.amount;
      }
    }
  }
  return months.values.toList();
});

class KasDonasiScreen extends ConsumerStatefulWidget {
  const KasDonasiScreen({super.key});

  @override
  ConsumerState<KasDonasiScreen> createState() => _KasDonasiScreenState();
}

class _KasDonasiScreenState extends ConsumerState<KasDonasiScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final summaryAsync = ref.watch(cashSummaryProvider);
    final summary = summaryAsync.valueOrNull;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // 1. PINNED APP BAR (Clean, non-overlapping header bar)
            SliverAppBar(
              pinned: true,
              floating: true,
              snap: true,
              backgroundColor: const Color(0xFF063D36),
              surfaceTintColor: Colors.transparent,
              elevation: innerBoxIsScrolled ? 2 : 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                onPressed: () => smartBack(context),
              ),
              title: Text(
                'Kas Majelis & Donasi',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.goldLuxury.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    'Transparan',
                    style: GoogleFonts.inter(
                      color: AppColors.goldSoft,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    final isKasTab = _tabController.index == 0;
                    final bisaTambah = isKasTab ? canManageCash(user) : canManageContent(user);

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isKasTab)
                          IconButton(
                            tooltip: 'Export Laporan Kas (PDF & Excel)',
                            onPressed: () async {
                              try {
                                final transactions = await ref.read(cashListProvider.future);
                                if (context.mounted) {
                                  KasExportBottomSheet.show(context, transactions);
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  KasExportBottomSheet.show(context, const []);
                                }
                              }
                            },
                            icon: const Icon(Icons.file_download_rounded, color: AppColors.goldSoft, size: 22),
                          ),
                        if (bisaTambah)
                          IconButton(
                            tooltip: isKasTab ? 'Tambah Transaksi' : 'Tambah Program Donasi',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => isKasTab
                                      ? const KasFormPage()
                                      : const DonationProgramFormPage(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),

            // 2. SLIVER TO BOX ADAPTER FOR KAS CARD (Seamless Deep Emerald Theme)
            SliverToBoxAdapter(
              child: Container(
                color: const Color(0xFF063D36),
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                child: _KasCardPremium(summaryAsync: summaryAsync, summary: summary),
              ),
            ),

            // 3. PINNED TABBAR SLIVER (Seamless Deep Emerald with curved bottom)
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                height: 48.0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF063D36),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: AppColors.goldLuxury,
                    indicatorWeight: 3.5,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelColor: AppColors.goldSoft,
                    unselectedLabelColor: Colors.white70,
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(text: 'Kas Majelis'),
                      Tab(text: 'Program Donasi'),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: const [_KasTab(), _DonasiTab()],
        ),
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyTabBarDelegate({required this.child, this.height = 44.0});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}

// ----------------------------------------------------------------------------
// TAB KAS — filter status + daftar transaksi + aksi verifikasi/kelola
// ----------------------------------------------------------------------------
class _KasTab extends ConsumerWidget {
  const _KasTab();

  static const List<({String label, String value})> _statusFilters = [
    (label: 'Semua', value: 'Semua'),
    (label: 'Menunggu', value: 'pending'),
    (label: 'Terverifikasi', value: 'verified'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final canManage = canManageCash(user);
    final canVerify = canVerifyCash(user);
    final selectedFilter = ref.watch(cashStatusFilterProvider);
    final transactionsAsync = ref.watch(cashListProvider);
    final monthlyAsync = ref.watch(_monthlyCashProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(cashListProvider);
        ref.invalidate(cashSummaryProvider);
        ref.invalidate(_monthlyCashProvider);
        await ref.read(cashListProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
        children: [
          // Filter status chip
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.map((filter) {
                final selected = selectedFilter == filter.value;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: selected,
                    label: Text(filter.label),
                    labelStyle: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    selectedColor: AppColors.emeraldPrimary,
                    backgroundColor:
                        Theme.of(context).cardTheme.color,
                    checkmarkColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? AppColors.emeraldPrimary
                          : const Color(0xFFE2E8F0),
                    ),
                    showCheckmark: false,
                    onSelected: (_) {
                      ref.read(cashStatusFilterProvider.notifier).state =
                          filter.value;
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Grafik bulanan arus kas (data nyata, terverifikasi)
          monthlyAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (error, _) => const SizedBox.shrink(),
            data: (months) {
              double maxValue = 0;
              for (final m in months) {
                maxValue = maxValue < m.income ? m.income : maxValue;
                maxValue = maxValue < m.expense ? m.expense : maxValue;
              }
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan Arus Kas Bulanan',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '4 bulan terakhir (transaksi terverifikasi)',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: months
                            .map(
                              (m) => _MonthBar(
                                month: m.label,
                                masuk: maxValue > 0
                                    ? (m.income / maxValue).clamp(0.0, 1.0)
                                    : 0.0,
                                keluar: maxValue > 0
                                    ? (m.expense / maxValue).clamp(0.0, 1.0)
                                    : 0.0,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Daftar transaksi
          transactionsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.emeraldPrimary,
                ),
              ),
            ),
            error: (error, _) => _ErrorRetryCard(
              message: 'Gagal memuat transaksi kas: '
                  '${AuthController.errorMessage(error)}',
              onRetry: () => ref.invalidate(cashListProvider),
            ),
            data: (transactions) {
              if (transactions.isEmpty) {
                return _EmptyCard(
                  icon: Icons.account_balance_wallet_outlined,
                  message: 'Belum ada transaksi kas'
                      '${selectedFilter == 'Semua' ? '' : ' pada filter ini'}.',
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Riwayat Transaksi',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...transactions.map(
                    (trx) => _CashTransactionTile(
                      transaction: trx,
                      canManage: canManage,
                      canVerify: canVerify,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CashTransactionTile extends ConsumerWidget {
  const _CashTransactionTile({
    required this.transaction,
    required this.canManage,
    required this.canVerify,
  });

  final CashTransaction transaction;
  final bool canManage;
  final bool canVerify;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trx = transaction;
    final isIn = trx.isIncome;
    final date = trx.transactionDate.toLocal();
    final dateText =
        '${date.day} ${_monthLabels[date.month - 1]} ${date.year}';
    final showMenu = canManage || canVerify;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 8,
          ),
          onTap: () => _showCashDetail(context, trx),
          leading: CircleAvatar(
            backgroundColor: (isIn ? AppColors.success : AppColors.danger)
                .withValues(alpha: 0.14),
            child: Icon(
              isIn
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: isIn ? AppColors.success : AppColors.danger,
            ),
          ),
          title: Text(
            trx.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${CashTransaction.labelOfType(trx.transactionType)} • $dateText',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    _StatusChip(
                      label: CashTransaction.labelOfStatus(
                        trx.verificationStatus,
                      ),
                      color: _statusColor(trx.verificationStatus),
                    ),
                  ],
                ),
                if (trx.createdBy.isNotEmpty)
                  Text(
                    'Dicatat oleh ${trx.createdBy}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (trx.verifiedBy.isNotEmpty)
                  Text(
                    'Diverifikasi oleh ${trx.verifiedBy}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: trx.verificationStatus == 'verified'
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          trailing: showMenu
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        '${isIn ? '+' : '-'}${formatRupiah(trx.amount)}',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isIn ? AppColors.success : AppColors.danger,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 20),
                      onSelected: (value) =>
                          _handleMenu(context, ref, value),
                      itemBuilder: (menuContext) => [
                        if (canVerify && trx.isPending) ...[
                          const PopupMenuItem(
                            value: 'verify',
                            child: Row(
                              children: [
                                Icon(Icons.check_rounded,
                                    size: 18, color: AppColors.success),
                                SizedBox(width: 8),
                                Text('Verifikasi'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'reject',
                            child: Row(
                              children: [
                                Icon(Icons.close_rounded,
                                    size: 18, color: AppColors.danger),
                                SizedBox(width: 8),
                                Text('Tolak'),
                              ],
                            ),
                          ),
                        ],
                        if (canManage)
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined,
                                    size: 18, color: AppColors.textSecondary),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                        if (canVerify)
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded,
                                    size: 18, color: AppColors.danger),
                                SizedBox(width: 8),
                                Text('Hapus'),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                )
              : Text(
                  '${isIn ? '+' : '-'}${formatRupiah(trx.amount)}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isIn ? AppColors.success : AppColors.danger,
                  ),
                ),
        ),
      ),
    );
  }

  void _handleMenu(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'verify':
        _setVerificationStatus(context, ref, 'verified');
        break;
      case 'reject':
        _setVerificationStatus(context, ref, 'rejected');
        break;
      case 'edit':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => KasFormPage(transaction: transaction),
          ),
        );
        break;
      case 'delete':
        _deleteTransaction(context, ref);
        break;
    }
  }

  Future<void> _setVerificationStatus(
    BuildContext context,
    WidgetRef ref,
    String status,
  ) async {
    final verified = status == 'verified';
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnack(context, 'Sesi berakhir. Silakan login kembali.',
          isError: true);
      return;
    }
    final ok = await _confirmAction(
      context,
      title: verified ? 'Verifikasi Transaksi?' : 'Tolak Transaksi?',
      message: verified
          ? 'Transaksi "${transaction.description}" akan diverifikasi dan '
              'dihitung ke saldo kas.'
          : 'Transaksi "${transaction.description}" akan ditolak dan tidak '
              'dihitung ke saldo kas.',
      confirmLabel: verified ? 'Verifikasi' : 'Tolak',
      confirmColor: verified ? AppColors.success : AppColors.danger,
    );
    if (!ok) return;

    try {
      await ref.read(cashRepositoryProvider).setVerificationStatus(
            transaction.id,
            status: status,
            verifiedBy: user.name,
          );
      ref.invalidate(cashListProvider);
      ref.invalidate(cashSummaryProvider);
      ref.invalidate(_monthlyCashProvider);
      if (!context.mounted) return;
      _showSnack(
        context,
        verified
            ? 'Transaksi berhasil diverifikasi.'
            : 'Transaksi ditolak.',
        isError: false,
      );
    } catch (error) {
      if (!context.mounted) return;
      _showSnack(
        context,
        'Gagal memproses transaksi: ${AuthController.errorMessage(error)}',
        isError: true,
      );
    }
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ok = await _confirmAction(
      context,
      title: 'Hapus Transaksi?',
      message:
          'Transaksi "${transaction.description}" akan dihapus permanen.',
      confirmLabel: 'Hapus',
      confirmColor: AppColors.danger,
    );
    if (!ok) return;

    try {
      await ref
          .read(cashRepositoryProvider)
          .deleteTransaction(transaction.id);
      ref.invalidate(cashListProvider);
      ref.invalidate(cashSummaryProvider);
      ref.invalidate(_monthlyCashProvider);
      if (!context.mounted) return;
      _showSnack(context, 'Transaksi berhasil dihapus.', isError: false);
    } catch (error) {
      if (!context.mounted) return;
      _showSnack(
        context,
        'Gagal menghapus transaksi: ${AuthController.errorMessage(error)}',
        isError: true,
      );
    }
  }

  void _showCashDetail(BuildContext context, CashTransaction trx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _CashDetailSheet(transaction: trx),
    );
  }
}

// ----------------------------------------------------------------------------
// TAB DONASI — daftar program + detail bottom sheet + verifikasi donasi
// ----------------------------------------------------------------------------
class _DonasiTab extends ConsumerWidget {
  const _DonasiTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programsAsync = ref.watch(donationProgramsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(donationProgramsProvider);
        await ref.read(donationProgramsProvider.future);
      },
      child: programsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
        ),
        error: (error, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            _ErrorRetryCard(
              message: 'Gagal memuat program donasi: '
                  '${AuthController.errorMessage(error)}',
              onRetry: () => ref.invalidate(donationProgramsProvider),
            ),
          ],
        ),
        data: (programs) {
          if (programs.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: const [
                _EmptyCard(
                  icon: Icons.volunteer_activism_outlined,
                  message: 'Belum ada program donasi.',
                ),
              ],
            );
          }
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            itemCount: programs.length,
            itemBuilder: (context, index) {
              final program = programs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _ProgramCard(
                  program: program,
                  onTap: () => _openProgramDetail(context, program),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openProgramDetail(BuildContext context, DonationProgram program) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        maxChildSize: 0.95,
        builder: (context, scrollController) => _ProgramDetailSheet(
          program: program,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

class _ProgramCard extends ConsumerWidget {
  const _ProgramCard({required this.program, required this.onTap});

  final DonationProgram program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final donationsAsync = ref.watch(donationsByProgramProvider(program.id));
    final verifiedDonations = donationsAsync.valueOrNull?.where((d) => d.isVerified).toList() ?? [];

    final actualCollected = verifiedDonations.fold<double>(0, (sum, d) => sum + d.amount);
    final displayCollected = actualCollected > 0 ? actualCollected : program.collectedAmount;
    final target = program.targetAmount > 0 ? program.targetAmount : 1.0;
    final progress = (displayCollected / target).clamp(0.0, 1.0);
    final progressPercent = (progress * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.goldLuxury.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.emeraldPrimary.withValues(alpha: 0.2),
                          AppColors.goldLuxury.withValues(alpha: 0.15),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4), width: 1),
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      color: AppColors.emeraldPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          program.title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Program Infaq & Sedekah Majelis',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(
                    label: DonationProgram.labelOfStatus(program.status),
                    color: _programStatusColor(program.status),
                  ),
                ],
              ),
              if (program.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  program.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.trending_up_rounded, color: AppColors.goldLuxury, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '$progressPercent% Terkumpul',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.goldLuxury,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Detail & Infaq →',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emeraldPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.goldLuxury,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dana Terkumpul',
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          formatRupiah(displayCollected),
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.emeraldPrimary),
                        ),
                      ],
                    ),
                    Container(width: 1, height: 26, color: Colors.grey.withValues(alpha: 0.3)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Target Dana',
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          formatRupiah(program.targetAmount),
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.goldLuxury),
                        ),
                      ],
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
}

class _ProgramDetailSheet extends ConsumerWidget {
  const _ProgramDetailSheet({
    required this.program,
    required this.scrollController,
  });

  final DonationProgram program;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final canVerify = canVerifyDonation(user);
    final donationsAsync =
        ref.watch(donationsByProgramProvider(program.id));

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      program.title,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(
                    label: DonationProgram.labelOfStatus(program.status),
                    color: _programStatusColor(program.status),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(Icons.file_download_outlined, size: 20, color: AppColors.emeraldPrimary),
                    tooltip: 'Export Laporan Donasi (PDF & Excel)',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () async {
                      final donations = ref.read(donationsByProgramProvider(program.id)).valueOrNull ?? const [];
                      DonationExportBottomSheet.show(context, program, donations);
                    },
                  ),
                  if (canManageContent(user)) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.emeraldPrimary),
                      tooltip: 'Edit Program',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DonationProgramFormPage(program: program),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.danger),
                      tooltip: 'Hapus Program',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () async {
                        final counts = await OrphanProtectionService.getDependencyCounts(
                          parentCollectionId: AppConfig.colDonationPrograms,
                          parentId: program.id,
                        );
                        final totalDonations = counts['Donasi'] ?? 0;

                        if (!context.mounted) return;

                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: Text('Hapus Program Donasi?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Program "${program.title}" akan dihapus.', style: GoogleFonts.inter()),
                                const SizedBox(height: 12),
                                Text('Data yang masih terhubung:', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text('• Donasi: $totalDonations', style: GoogleFonts.inter(color: totalDonations > 0 ? AppColors.danger : AppColors.textPrimary, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 12),
                                Text(totalDonations > 0 ? 'Peringatan: Program tidak dapat dihapus karena masih memiliki riwayat donasi aktif.' : 'Lanjutkan penghapusan?', style: GoogleFonts.inter(fontSize: 12)),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dialogContext).pop(false),
                                child: Text('Batal', style: GoogleFonts.inter()),
                              ),
                              if (totalDonations == 0)
                                FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                                  onPressed: () => Navigator.of(dialogContext).pop(true),
                                  child: Text('Hapus', style: GoogleFonts.inter()),
                                ),
                            ],
                          ),
                        ) ?? false;

                        if (!ok) return;

                        try {
                          await ref.read(donationRepositoryProvider).deleteProgram(program.id);
                          ref.invalidate(donationProgramsProvider);
                          if (context.mounted) {
                            Navigator.pop(context);
                            _showSnack(context, 'Program donasi berhasil dihapus.');
                          }
                        } catch (e) {
                          if (context.mounted) {
                            _showSnack(context, 'Gagal menghapus program: $e', isError: true);
                          }
                        }
                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Progress Donasi',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${program.progressPercent}%',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.goldLuxury,
                    ),
                  ),
                  Text(
                    '${formatRupiah(program.collectedAmount)} dari '
                    '${formatRupiah(program.targetAmount)}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: program.progress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.goldLuxury,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Deskripsi',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                program.description.isEmpty
                    ? 'Tidak ada deskripsi.'
                    : program.description,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.goldLuxury.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.goldLuxury.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_balance_rounded,
                      color: AppColors.goldLuxury,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            program.accountNumber.isEmpty
                                ? 'Rekening belum tersedia'
                                : program.accountNumber,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (program.accountName.isNotEmpty)
                            Text(
                              'a.n. ${program.accountName}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (program.accountNumber.isNotEmpty)
                      IconButton(
                        tooltip: 'Salin nomor rekening',
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 20,
                          color: AppColors.emeraldPrimary,
                        ),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: program.accountNumber),
                          );
                          if (!context.mounted) return;
                          _showSnack(
                            context,
                            'Nomor rekening disalin.',
                            isError: false,
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Riwayat Donasi',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              donationsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.emeraldPrimary,
                    ),
                  ),
                ),
                error: (error, _) => _ErrorRetryCard(
                  message: 'Gagal memuat riwayat donasi: '
                      '${AuthController.errorMessage(error)}',
                  onRetry: () => ref.invalidate(
                    donationsByProgramProvider(program.id),
                  ),
                ),
                data: (donations) {
                  if (donations.isEmpty) {
                    return _EmptyCard(
                      icon: Icons.history_rounded,
                      message: 'Belum ada donasi pada program ini.',
                      compact: true,
                    );
                  }
                  return Column(
                    children: donations
                        .map(
                          (donation) => _DonationTile(
                            donation: donation,
                            canVerify: canVerify,
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
        if (program.isActive)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.volunteer_activism_rounded),
                  label: Text(
                    'Donasi Sekarang',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emeraldPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DonationFormPage(program: program),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DonationTile extends ConsumerWidget {
  const _DonationTile({required this.donation, required this.canVerify});

  final Donation donation;
  final bool canVerify;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = donation.donationDate.toLocal();
    final dateText =
        '${date.day} ${_monthLabels[date.month - 1]} ${date.year}';
    final viewer = ref.watch(authStateProvider).valueOrNull;
    final displayName = donorDisplayName(donation, viewer);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          onTap: () => _showDonationDetail(context, donation, viewer),
          leading: CircleAvatar(
            backgroundColor:
                AppColors.emeraldPrimary.withValues(alpha: 0.12),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.emeraldPrimary,
              size: 20,
            ),
          ),
          title: Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text(
                    dateText,
                    style: GoogleFonts.inter(fontSize: 12),
                  ),
                  _StatusChip(
                    label: Donation.labelOfStatus(donation.status),
                    color: donation.isVerified
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ],
              ),
              if (donation.note.isNotEmpty)
                Text(
                  donation.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondary,
                  ),
                ),
              if (donation.createdBy.isNotEmpty)
                Text(
                  'Dicatat oleh ${donation.createdBy}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              if (donation.verifiedBy.isNotEmpty)
                Text(
                  'Diverifikasi oleh ${donation.verifiedBy}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: donation.isVerified
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  formatRupiah(donation.amount),
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldLuxury,
                  ),
                ),
              ),
              if (canVerify && !donation.isVerified) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Verifikasi donasi',
                  icon: const Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.success,
                  ),
                  onPressed: () => _verifyDonation(context, ref, true),
                ),
                IconButton(
                  tooltip: 'Tolak donasi',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.danger,
                  ),
                  onPressed: () => _verifyDonation(context, ref, false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _verifyDonation(
    BuildContext context,
    WidgetRef ref,
    bool verify,
  ) async {
    final ok = await _confirmAction(
      context,
      title: verify ? 'Verifikasi Donasi?' : 'Tolak Donasi?',
      message: verify
          ? 'Donasi "${donation.donorName}" sebesar '
              '${formatRupiah(donation.amount)} akan diverifikasi dan '
              'dihitung ke program.'
          : 'Donasi "${donation.donorName}" akan ditolak dan tidak dihitung '
              'ke program.',
      confirmLabel: verify ? 'Verifikasi' : 'Tolak',
      confirmColor: verify ? AppColors.success : AppColors.danger,
    );
    if (!ok) return;

    try {
      final user = ref.read(authStateProvider).valueOrNull;
      final repository = ref.read(donationRepositoryProvider);
      if (verify) {
        await repository.verifyDonation(
          donationId: donation.id,
          programId: donation.programId,
          amount: donation.amount,
          verifiedBy: user?.name ?? '',
        );
      } else {
        await repository.rejectDonation(donation.id,
            verifiedBy: user?.name ?? '');
      }
      ref.invalidate(donationsByProgramProvider(donation.programId));
      ref.invalidate(donationProgramsProvider);
      if (!context.mounted) return;
      _showSnack(
        context,
        verify ? 'Donasi berhasil diverifikasi.' : 'Donasi ditolak.',
        isError: false,
      );
    } catch (error) {
      if (!context.mounted) return;
      _showSnack(
        context,
        'Gagal memproses donasi: ${AuthController.errorMessage(error)}',
        isError: true,
      );
    }
  }

  void _showDonationDetail(
    BuildContext context,
    Donation donation,
    UserEntity? viewer,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _DonationDetailSheet(
        donation: donation,
        viewer: viewer,
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// WIDGET BERSAMA & HELPER
// ----------------------------------------------------------------------------


class _MonthBar extends StatelessWidget {
  final String month;
  final double masuk;
  final double keluar;

  const _MonthBar({
    required this.month,
    required this.masuk,
    required this.keluar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 12,
                height: 100 * masuk,
                decoration: BoxDecoration(
                  color: AppColors.emeraldPrimary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 12,
                height: 100 * keluar,
                decoration: BoxDecoration(
                  color: AppColors.goldLuxury,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          month,
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _ErrorRetryCard extends StatelessWidget {
  const _ErrorRetryCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: AppColors.danger,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                'Coba Lagi',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.message,
    this.compact = false,
  });

  final IconData icon;
  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: compact ? 24 : 48,
        ),
        child: Column(
          children: [
            Icon(icon, size: compact ? 28 : 40, color: AppColors.textSecondary),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'verified':
      return AppColors.success;
    case 'rejected':
      return AppColors.danger;
    default:
      return AppColors.warning;
  }
}

Color _programStatusColor(String status) {
  switch (status) {
    case 'aktif':
      return AppColors.success;
    case 'selesai':
      return AppColors.emeraldPrimary;
    case 'ditutup':
      return AppColors.warning;
    default:
      return AppColors.textSecondary;
  }
}

void _showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: GoogleFonts.inter()),
      backgroundColor: isError ? AppColors.danger : AppColors.success,
    ),
  );
}

Future<bool> _confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required Color confirmColor,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        title,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
      ),
      content: Text(message, style: GoogleFonts.inter()),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text('Batal', style: GoogleFonts.inter()),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: confirmColor),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel, style: GoogleFonts.inter()),
        ),
      ],
    ),
  );
  return result ?? false;
}

// ----------------------------------------------------------------------------
// DETAIL RIWAYAT DONASI — bottom sheet info lengkap + foto bukti transfer.
// Nama asli donatur anonim hanya tampil untuk pengurus/ketua/super admin.
// ----------------------------------------------------------------------------
class _DonationDetailSheet extends StatelessWidget {
  const _DonationDetailSheet({required this.donation, required this.viewer});

  final Donation donation;
  final UserEntity? viewer;

  @override
  Widget build(BuildContext context) {
    final date = donation.donationDate.toLocal();
    final dateText =
        '${date.day} ${_monthLabels[date.month - 1]} ${date.year}';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    donorDisplayName(donation, viewer),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                _StatusChip(
                  label: Donation.labelOfStatus(donation.status),
                  color: donation.isVerified
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              formatRupiah(donation.amount),
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.goldLuxury,
              ),
            ),
            const SizedBox(height: 16),
            _detailRow('Tanggal Donasi', dateText),
            _detailRow('Dicatat oleh', donation.createdBy.isEmpty
                ? '-'
                : donation.createdBy),
            if (donation.verifiedBy.isNotEmpty)
              _detailRow(
                donation.isVerified
                    ? 'Diverifikasi oleh'
                    : 'Diproses (ditolak) oleh',
                donation.verifiedBy,
              ),
            if (donation.note.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Catatan',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                donation.note,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (donation.proofImage.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Foto Bukti Transfer',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GestureDetector(
                  onTap: () => _openProofFullscreen(context),
                  child: CachedNetworkImage(
                    imageUrl: urlBuktiDonasi(donation.proofImage),
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      padding: const EdgeInsets.all(24),
                      color: AppColors.lightBg,
                      child: const Icon(
                        Icons.broken_image_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openProofFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            title: const Text('Foto Bukti Transfer'),
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: urlBuktiDonasi(donation.proofImage),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// DETAIL TRANSAKSI KAS — bottom sheet info lengkap + foto bukti (jika ada).
// Menampilkan pencatat dan verifikator secara eksplisit.
// ----------------------------------------------------------------------------
class _CashDetailSheet extends StatelessWidget {
  const _CashDetailSheet({required this.transaction});

  final CashTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final trx = transaction;
    final date = trx.transactionDate.toLocal();
    final dateText =
        '${date.day} ${_monthLabels[date.month - 1]} ${date.year}';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    CashTransaction.labelOfType(trx.transactionType),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                _StatusChip(
                  label: CashTransaction.labelOfStatus(trx.verificationStatus),
                  color: _statusColor(trx.verificationStatus),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${trx.isIncome ? '+' : '-'}${formatRupiah(trx.amount)}',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: trx.isIncome ? AppColors.success : AppColors.danger,
              ),
            ),
            const SizedBox(height: 16),
            _detailRow('Tanggal Transaksi', dateText),
            _detailRow(
              'Dicatat oleh',
              trx.createdBy.isEmpty ? '-' : trx.createdBy,
            ),
            if (trx.verifiedBy.isNotEmpty)
              _detailRow(
                trx.isVerified ? 'Diverifikasi oleh' : 'Ditolak oleh',
                trx.verifiedBy,
              ),
            if (trx.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Keterangan',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                trx.description,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (trx.proofImage.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Foto Bukti',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GestureDetector(
                  onTap: () => _openProofFullscreen(context),
                  child: CachedNetworkImage(
                    imageUrl: urlBuktiDonasi(trx.proofImage),
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      padding: const EdgeInsets.all(24),
                      color: AppColors.lightBg,
                      child: const Icon(
                        Icons.broken_image_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openProofFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            title: const Text('Foto Bukti'),
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: urlBuktiDonasi(transaction.proofImage),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KasCardPremium extends StatelessWidget {
  const _KasCardPremium({required this.summaryAsync, required this.summary});

  final AsyncValue<CashSummary> summaryAsync;
  final CashSummary? summary;

  @override
  Widget build(BuildContext context) {
    final income = summary?.income ?? 0;
    final expense = summary?.expense ?? 0;
    final balance = summary?.balance ?? 0;
    final utilization = income > 0 ? ((expense / income) * 100).clamp(0, 100).toStringAsFixed(0) : '0';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF094D42),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFD4A652).withValues(alpha: 0.6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4A652).withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFD4A652).withValues(alpha: 0.5)),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Color(0xFFF7E8C2),
                      size: 12,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'SALDO KAS SAAT INI',
                    style: GoogleFonts.inter(
                      color: const Color(0xFFF7E8C2),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD4A652).withValues(alpha: 0.3)),
                ),
                child: Text(
                  '📊 $utilization% Tersalurkan',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFFF7E8C2),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          summaryAsync.isLoading
              ? Text('Memuat...', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w700))
              : AnimatedCurrencyText(
                  value: balance,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatMiniBoxPremium(
                  label: 'Pemasukan',
                  value: income,
                  color: const Color(0xFF4ADE80),
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatMiniBoxPremium(
                  label: 'Pengeluaran',
                  value: expense,
                  color: const Color(0xFFF87171),
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatMiniBoxPremium extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const _StatMiniBoxPremium({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 10),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: const Color(0xFFF7E8C2).withValues(alpha: 0.9),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
          AnimatedCurrencyText(
            value: value,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedCurrencyText extends StatelessWidget {
  final double value;
  final TextStyle style;
  final Duration duration;

  const AnimatedCurrencyText({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 850),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(
          formatRupiah(animatedValue),
          style: style,
        );
      },
    );
  }
}
