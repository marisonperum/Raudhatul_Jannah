// ============================================================================
// LAYAR PENGUMUMAN & UNDANGAN — Pusat Informasi Resmi Majelis
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/error/failure.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/pengumuman/domain/entities/pengumuman_entity.dart';
import '../features/pengumuman/domain/services/undangan_pdf_generator.dart';
import '../features/pengumuman/pages/pengumuman_form_page.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

class PengumumanScreen extends ConsumerStatefulWidget {
  const PengumumanScreen({super.key});

  @override
  ConsumerState<PengumumanScreen> createState() => _PengumumanScreenState();
}

class _PengumumanScreenState extends ConsumerState<PengumumanScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _confirmDelete(PengumumanItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Pengumuman?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Pengumuman "${item.title}" akan dihapus permanen. Lanjutkan?',
          style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Batal', style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Hapus', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(pengumumanRepositoryProvider).deleteAnnouncement(item.id);
      ref.invalidate(pengumumanListProvider);
      _showSnack('Pengumuman berhasil dihapus.');
    } catch (e) {
      _showSnack(
        e is Failure ? e.message : 'Gagal menghapus pengumuman.',
        isError: true,
      );
    }
  }

  void _openForm({PengumumanItem? item}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PengumumanFormPage(item: item)),
    );
    if (saved == true) ref.invalidate(pengumumanListProvider);
  }

  void _showPdfOptionsSheet(BuildContext context, PengumumanItem item) {
    final user = ref.read(authStateProvider).valueOrNull;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Opsi Dokumen Undangan PDF',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.emeraldPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Undangan resmi majelis format dokumen PDF.',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await UndanganPdfGenerator.generateAndPrint(
                    user: user,
                    invitation: item,
                  );
                } catch (e) {
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Gagal mencetak: $e'),
                        backgroundColor: AppColors.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.print_rounded, size: 20),
              label: Text(
                'Pratinjau & Cetak PDF',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.emeraldPrimary,
                side: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await UndanganPdfGenerator.generateAndDownload(
                    user: user,
                    invitation: item,
                  );
                } catch (e) {
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Gagal mengunduh: $e'),
                        backgroundColor: AppColors.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.download_rounded, size: 20),
              label: Text(
                'Unduh / Simpan PDF (Bagikan)',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final canManage = canManageContent(user);
    final canDelete = canDeleteContent(user);
    final announcementsAsync = ref.watch(pengumumanListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;

    final filteredList = (announcementsAsync.valueOrNull ?? const <PengumumanItem>[])
        .where((item) {
          final query = _searchController.text.toLowerCase();
          return item.title.toLowerCase().contains(query) ||
              item.content.toLowerCase().contains(query);
        })
        .toList();

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Column(
          children: [
            // Immersive Emerald Gradient Hero Header
            Container(
              padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 16),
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
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 16,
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
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Pengumuman & Undangan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Pusat Informasi & Undangan Resmi Majelis',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.goldSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (canManage) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _openForm(),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.goldLuxury.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add_rounded, color: AppColors.goldSoft, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Buat',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.goldSoft,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search Bar
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Cari pengumuman atau undangan...',
                        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 13),
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.goldLuxury, size: 18),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, color: Colors.white70, size: 16),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.black.withValues(alpha: 0.22),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Content List Section
            Expanded(
              child: announcementsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
                ),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          error is Failure ? error.message : 'Gagal memuat informasi.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.emeraldPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: () => ref.invalidate(pengumumanListProvider),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text('Coba Lagi', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (items) {
                  if (filteredList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.campaign_outlined, size: 56, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            _searchController.text.isEmpty
                                ? 'Belum ada pengumuman / undangan'
                                : 'Tidak ada informasi ditemukan',
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(pengumumanListProvider),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final p = filteredList[index];
                        final isUndangan = p.isUndangan;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: isUndangan
                                    ? AppColors.goldLuxury.withValues(alpha: 0.6)
                                    : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                width: isUndangan ? 1.4 : 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header Tile Row: Badge, Icon, Date, Options Menu
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: isUndangan
                                              ? AppColors.goldLuxury.withValues(alpha: 0.18)
                                              : AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          isUndangan ? Icons.mark_email_read_rounded : Icons.campaign_rounded,
                                          color: isUndangan ? const Color(0xFFB45309) : AppColors.emeraldPrimary,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isUndangan
                                              ? AppColors.goldLuxury.withValues(alpha: 0.18)
                                              : AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isUndangan ? 'Undangan (${p.targetBlok ?? 'Semua'})' : 'Pengumuman Resmi',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: isUndangan ? const Color(0xFF92400E) : AppColors.emeraldPrimary,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      if (p.priority != 'Normal') ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: p.priority == 'Mendesak'
                                                ? Colors.red.withValues(alpha: 0.15)
                                                : AppColors.goldLuxury.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            p.priority,
                                            style: GoogleFonts.plusJakartaSans(
                                              color: p.priority == 'Mendesak' ? Colors.red : const Color(0xFF92400E),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const Spacer(),
                                      Text(
                                        _formatDate(p.publishDate),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (canManage || canDelete) ...[
                                        const SizedBox(width: 4),
                                        PopupMenuButton<String>(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textSecondary),
                                          onSelected: (action) {
                                            if (action == 'edit') {
                                              _openForm(item: p);
                                            } else if (action == 'delete') {
                                              _confirmDelete(p);
                                            }
                                          },
                                          itemBuilder: (menuContext) => [
                                            if (canManage)
                                              PopupMenuItem(
                                                value: 'edit',
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.edit_rounded, size: 18, color: AppColors.emeraldPrimary),
                                                    const SizedBox(width: 10),
                                                    Text('Edit', style: GoogleFonts.plusJakartaSans()),
                                                  ],
                                                ),
                                              ),
                                            if (canDelete)
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                                    const SizedBox(width: 10),
                                                    Text('Hapus', style: GoogleFonts.plusJakartaSans(color: Colors.red)),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  // Title
                                  Text(
                                    p.title,
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),

                                  if (isUndangan) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.goldLuxury),
                                        const SizedBox(width: 4),
                                        Text(
                                          p.eventDate != null ? _formatDate(p.eventDate!) : _formatDate(p.publishDate),
                                          style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.goldLuxury),
                                        ),
                                        if (p.eventStartTime.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          const Icon(Icons.access_time_rounded, size: 12, color: AppColors.textSecondary),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${p.eventStartTime}${p.eventEndTime.isNotEmpty ? " - ${p.eventEndTime}" : ""}',
                                            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (p.eventLocation.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textSecondary),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              p.eventLocation,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],

                                  const SizedBox(height: 6),

                                  // Summary Content (3 lines for Pengumuman, 2 lines for Undangan)
                                  Text(
                                    p.content,
                                    maxLines: isUndangan ? 2 : 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      height: 1.45,
                                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                                    ),
                                  ),

                                  // PDF Action Button for Undangan
                                  if (isUndangan) ...[
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () => _showPdfOptionsSheet(context, p),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.emeraldPrimary.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppColors.emeraldPrimary.withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.picture_as_pdf_rounded,
                                              size: 16,
                                              color: AppColors.emeraldPrimary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '📄 Lihat / Unduh Undangan PDF',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.emeraldPrimary,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                              size: 16,
                                              color: AppColors.emeraldPrimary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
