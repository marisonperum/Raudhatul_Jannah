// ============================================================================
// PENGURUS SCREEN — Executive Leadership Command Center (Panel Ketua & Pengurus)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../features/agenda/pages/agenda_form_page.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart' show formatRupiah;
import '../features/donasi/providers/donasi_providers.dart';
import '../features/galeri/pages/album_form_page.dart';
import '../features/galeri/providers/galeri_providers.dart';
import '../features/hadits/pages/hadits_form_page.dart';
import '../features/inventaris/providers/inventaris_providers.dart';
import '../features/kas/pages/kas_form_page.dart';
import '../features/kas/providers/kas_providers.dart';
import '../features/pengumuman/pages/pengumuman_form_page.dart';
import '../features/jamaah/providers/jamaah_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

class PengurusScreen extends ConsumerStatefulWidget {
  const PengurusScreen({super.key});

  @override
  ConsumerState<PengurusScreen> createState() => _PengurusScreenState();
}

class _PengurusScreenState extends ConsumerState<PengurusScreen> {
  static const List<String> _islamicQuotes = [
    "\"Sebaik-baik manusia adalah yang paling bermanfaat bagi manusia lainnya.\" — (HR. Ahmad)",
    "\"Kepemimpinan adalah amanah, dan setiap amanah akan dimintai pertanggungjawaban di hadapan Allah SWT.\"",
    "\"Bekerjasamalah dalam kebajikan dan takwa, dan jangan bekerja sama dalam dosa dan permusuhan.\" — (QS. Al-Ma'idah: 2)",
    "\"Sesungguhnya Allah mencintai orang yang apabila bekerja, ia melaksanakannya dengan ihsan (profesional & optimal).\"",
    "\"Kunci keberhasilan sebuah organisasi adalah musyawarah, transparansi, dan amanah dalam pelayanan.\"",
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;

    // Watch Data Providers for Executive Dashboard
    final cashSummaryAsync = ref.watch(cashSummaryProvider);
    final cashSummary = cashSummaryAsync.valueOrNull;
    final jamaahAsync = ref.watch(jamaahListProvider);
    final jamaahList = jamaahAsync.valueOrNull ?? [];
    final agendaAsync = ref.watch(agendaListProvider);
    final agendaList = agendaAsync.valueOrNull ?? [];
    final donationAsync = ref.watch(donationProgramsProvider);
    final donationList = donationAsync.valueOrNull ?? [];
    final albumsAsync = ref.watch(albumsListProvider);
    final albumsList = albumsAsync.valueOrNull ?? [];
    final inventarisAsync = ref.watch(inventarisListProvider);
    final inventarisList = inventarisAsync.valueOrNull ?? [];

    final pendingJamaah = jamaahList.where((j) => j.isPending).length;
    final activeJamaah = jamaahList.where((j) => j.isAktif).length;
    final totalPengurus = jamaahList.where((j) => j.isExecutive && !j.isHidden).length;

    final isKetua = user?.role == UserRole.ketua || user?.role == UserRole.superAdmin;
    final userName = user?.name ?? 'Ketua Majelis';

    // Daily Rotating Quote based on Day of Year
    final quoteIndex = DateTime.now().day % _islamicQuotes.length;
    final dailyQuote = _islamicQuotes[quoteIndex];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B132B) : const Color(0xFFF1F5F9),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Column(
          children: [
            // 1. EXECUTIVE LEADERSHIP HEADER
            Container(
              padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [Color(0xFF021B18), Color(0xFF04302A), AppColors.emeraldDark, AppColors.emeraldPrimary]
                      : const [Color(0xFF022B26), Color(0xFF04423A), AppColors.emeraldPrimary, Color(0xFF0D685C)],
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        onPressed: () => smartBack(context),
                      ),
                      const SizedBox(width: 8),
                      // Leader Avatar with Gold Border
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.goldLuxury, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.goldLuxury.withValues(alpha: 0.3),
                          child: const Icon(Icons.person_rounded, color: AppColors.goldSoft, size: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang, $userName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '“Semoga Allah memudahkan amanah dan pelayanan kepada jamaah.”',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.goldSoft,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Organization Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Aktif',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Dashboard Body
            Expanded(
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  // 2. PESAN HARI INI (Motivasi Kepemimpinan Islam)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldLuxury.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.goldLuxury.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.auto_awesome_rounded, color: AppColors.goldLuxury, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PESAN KEPEMIMPINAN HARI INI',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.goldLuxury,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                dailyQuote,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  fontStyle: FontStyle.italic,
                                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. MINI INSIGHT CARDS (Statistik Card)
                  Row(
                    children: [
                      Expanded(
                        child: _MiniInsightCard(
                          title: 'Saldo Kas',
                          value: formatRupiah(cashSummary?.balance ?? 0),
                          subtitle: 'Saldo tersedia',
                          icon: Icons.account_balance_wallet_rounded,
                          color: AppColors.emeraldPrimary,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniInsightCard(
                          title: 'Agenda Mendatang',
                          value: '${agendaList.length}',
                          subtitle: 'Kegiatan terjadwal',
                          icon: Icons.event_note_rounded,
                          color: AppColors.goldLuxury,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniInsightCard(
                          title: 'Pending Approval',
                          value: '$pendingJamaah',
                          subtitle: 'Perlu tindakan',
                          icon: Icons.how_to_reg_rounded,
                          color: pendingJamaah > 0 ? AppColors.warning : AppColors.success,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniInsightCard(
                          title: 'Donasi Aktif',
                          value: '${donationList.where((d) => d.isActive).length}',
                          subtitle: 'Program berjalan',
                          icon: Icons.volunteer_activism_rounded,
                          color: AppColors.greenSecondary,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 4. VERIFIKASI JAMAAH PRIORITY BANNER
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: pendingJamaah > 0
                          ? AppColors.warning.withValues(alpha: 0.12)
                          : AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: pendingJamaah > 0
                            ? AppColors.warning.withValues(alpha: 0.4)
                            : AppColors.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: pendingJamaah > 0 ? AppColors.warning : AppColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            pendingJamaah > 0 ? Icons.notification_important_rounded : Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Verifikasi Jamaah Baru',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                pendingJamaah > 0
                                    ? '$pendingJamaah anggota menunggu persetujuan ketua/pengurus.'
                                    : 'Semua pendaftaran jamaah telah diverifikasi.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: pendingJamaah > 0 ? AppColors.warning : AppColors.success,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => context.push('/jamaah'),
                          child: Text(
                            pendingJamaah > 0 ? 'Tinjau' : 'Kelola',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 5. AKSI CEPAT (Horizontal Scroll Action Card)
                  Text(
                    'Aksi Cepat Pimpinan',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 88,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _QuickActionCard(
                          icon: Icons.event_note_rounded,
                          label: 'Buat Agenda',
                          color: AppColors.emeraldPrimary,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const AgendaFormPage()));
                          },
                        ),
                        _QuickActionCard(
                          icon: Icons.campaign_rounded,
                          label: 'Pengumuman',
                          color: AppColors.goldLuxury,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const PengumumanFormPage()));
                          },
                        ),
                        _QuickActionCard(
                          icon: Icons.menu_book_rounded,
                          label: 'Tambah Hadits',
                          color: Colors.indigo,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const HaditsFormPage()));
                          },
                        ),
                        _QuickActionCard(
                          icon: Icons.payments_rounded,
                          label: 'Input Kas',
                          color: AppColors.success,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const KasFormPage()));
                          },
                        ),
                        _QuickActionCard(
                          icon: Icons.how_to_reg_rounded,
                          label: 'Verifikasi',
                          color: AppColors.warning,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            context.push('/jamaah');
                          },
                        ),
                        _QuickActionCard(
                          icon: Icons.add_photo_alternate_rounded,
                          label: 'Tambah Album',
                          color: Colors.purple,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const AlbumFormPage()));
                          },
                        ),
                        _QuickActionCard(
                          icon: Icons.inventory_2_rounded,
                          label: 'Inventaris',
                          color: Colors.blue,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            context.push('/inventaris');
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 6. KHUSUS MODUL ORGANISASI & ADMINISTRASI MAJELIS
                  Text(
                    'Administrasi & Manajemen Organisasi',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _FeatureCard(
                    title: 'Struktur Organisasi Sederhana',
                    subtitle: '$activeJamaah Anggota Aktif • $totalPengurus Pejabat & Pengurus Inti',
                    icon: Icons.account_tree_rounded,
                    color: AppColors.emeraldPrimary,
                    isDark: isDark,
                    onTap: () => context.push('/struktur'),
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    title: 'Agenda & Kegiatan',
                    subtitle: '${agendaList.length} Agenda Aktif • Kelola pengajian rutin & penceramah',
                    icon: Icons.calendar_month_rounded,
                    color: AppColors.goldLuxury,
                    isDark: isDark,
                    onTap: () => context.push('/kegiatan'),
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    title: 'Kas & Donasi Majelis',
                    subtitle: '${formatRupiah(cashSummary?.balance ?? 0)} • Laporan keuangan organisasi transparan',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppColors.success,
                    isDark: isDark,
                    onTap: () => context.push('/kas-donasi'),
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    title: 'Pustaka Hadits & Tausiyah',
                    subtitle: 'Kelola koleksi hadits harian untuk jamaah',
                    icon: Icons.menu_book_rounded,
                    color: Colors.indigo,
                    isDark: isDark,
                    onTap: () => context.push('/hadits'),
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    title: 'Galeri Foto & Album',
                    subtitle: '${albumsList.length} Album • Dokumentasi kegiatan majelis',
                    icon: Icons.photo_library_rounded,
                    color: Colors.purple,
                    isDark: isDark,
                    onTap: () => context.push('/galeri'),
                  ),
                  const SizedBox(height: 10),
                  _FeatureCard(
                    title: 'Inventaris & Aset Majelis',
                    subtitle: '${inventarisList.length} Barang • Karpet, sound system & perlengkapan',
                    icon: Icons.inventory_2_rounded,
                    color: Colors.blue,
                    isDark: isDark,
                    onTap: () => context.push('/inventaris'),
                  ),

                  // 7. KHUSUS PANEL KETUA (Persetujuan Cepat & Statistik Organisasi)
                  if (isKetua) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldLuxury.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.security_rounded, color: AppColors.goldLuxury, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'COMMAND CENTER KETUA MAJELIS',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.goldLuxury,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Ringkasan Statistik & Persetujuan Cepat',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _OrgStatBadge(
                                  label: 'Total Jamaah',
                                  value: '${jamaahList.length}',
                                  icon: Icons.groups_rounded,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _OrgStatBadge(
                                  label: 'Total Pengurus',
                                  value: '$totalPengurus',
                                  icon: Icons.admin_panel_settings_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _OrgStatBadge(
                                  label: 'Agenda Bulan Ini',
                                  value: '${agendaList.length}',
                                  icon: Icons.event_available_rounded,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _OrgStatBadge(
                                  label: 'Album Galeri',
                                  value: '${albumsList.length}',
                                  icon: Icons.photo_album_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.goldLuxury,
                                side: const BorderSide(color: AppColors.goldLuxury),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => context.push('/jamaah'),
                              icon: const Icon(Icons.verified_user_rounded, size: 18),
                              label: Text(
                                'Tinjau & Verifikasi Pendaftaran ($pendingJamaah Pending)',
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 12.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mini Insight Card (Statistik Card)
class _MiniInsightCard extends StatelessWidget {
  const _MiniInsightCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Icon(Icons.trending_up_rounded, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Quick Action Horizontal Scroll Card Component
class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 76,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white70 : AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Feature Card Component (Administrasi Majelis)
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Org Stat Badge Component
class _OrgStatBadge extends StatelessWidget {
  const _OrgStatBadge({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.goldLuxury),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(fontSize: 10.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
