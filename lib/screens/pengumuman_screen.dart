import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/error/failure.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/pengumuman/domain/entities/pengumuman_entity.dart';
import '../features/pengumuman/domain/services/undangan_pdf_generator.dart';
import '../features/pengumuman/pages/pengumuman_form_page.dart';
import '../theme/app_theme.dart';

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
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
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
          style: GoogleFonts.inter(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Batal', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Hapus', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final canManage = canManageContent(user);
    final canDelete = canDeleteContent(user);
    final announcementsAsync = ref.watch(pengumumanListProvider);

    final filteredList = (announcementsAsync.valueOrNull ?? const <PengumumanItem>[])
        .where((item) {
          final query = _searchController.text.toLowerCase();
          return item.title.toLowerCase().contains(query) ||
              item.content.toLowerCase().contains(query);
        })
        .toList();

    return Scaffold(
      body: Column(
        children: [
          // Seamless Emerald-Gold Gradient Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.emeraldDark, AppColors.emeraldPrimary],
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
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Pengumuman & Undangan',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (canManage) ...[
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.goldLuxury,
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => _openForm(),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: Text(
                          'Buat Baru',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Cari pengumuman atau undangan...',
                    hintStyle: GoogleFonts.inter(color: Colors.white70, fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List of Pengumuman & Undangan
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
                        error is Failure ? error.message : 'Gagal memuat pengumuman.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emeraldPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () => ref.invalidate(pengumumanListProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(
                          'Coba Lagi',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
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
                              : 'Tidak ada pengumuman ditemukan',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(pengumumanListProvider),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final p = filteredList[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: p.isUndangan ? AppColors.goldLuxury.withValues(alpha: 0.5) : const Color(0xFFE2E8F0),
                              width: p.isUndangan ? 1.5 : 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: p.isUndangan
                                        ? AppColors.goldLuxury.withValues(alpha: 0.2)
                                        : AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    p.isUndangan ? Icons.mark_email_read_rounded : Icons.campaign_rounded,
                                    color: p.isUndangan ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: p.isUndangan
                                                  ? AppColors.goldLuxury.withValues(alpha: 0.2)
                                                  : AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              p.isUndangan ? 'Undangan (${p.targetBlok ?? 'Semua'})' : 'Pengumuman',
                                              style: GoogleFonts.inter(
                                                color: p.isUndangan ? const Color(0xFF92400E) : AppColors.emeraldPrimary,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            _formatDate(p.publishDate),
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        p.title,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        p.content,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          height: 1.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      if (p.isUndangan) ...[
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppColors.emeraldPrimary,
                                              side: const BorderSide(color: AppColors.emeraldPrimary, width: 1.2),
                                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                            ),
                                            onPressed: () async {
                                              showModalBottomSheet(
                                                context: context,
                                                shape: const RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                                                ),
                                                builder: (ctx) => Padding(
                                                  padding: const EdgeInsets.all(24),
                                                  child: Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                                    children: [
                                                      Text(
                                                        'Opsi Undangan PDF',
                                                        style: GoogleFonts.poppins(
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.w700,
                                                          color: AppColors.emeraldPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 16),
                                                      ElevatedButton.icon(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: AppColors.emeraldPrimary,
                                                          foregroundColor: Colors.white,
                                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(16),
                                                          ),
                                                        ),
                                                        onPressed: () async {
                                                          Navigator.pop(ctx);
                                                          final messenger = ScaffoldMessenger.of(context);
                                                          try {
                                                            await UndanganPdfGenerator.generateAndPrint(
                                                              user: user,
                                                              invitation: p,
                                                            );
                                                          } catch (e) {
                                                            if (mounted) {
                                                              messenger.showSnackBar(
                                                                SnackBar(content: Text('Gagal mencetak: $e'), backgroundColor: AppColors.danger),
                                                              );
                                                            }
                                                          }
                                                        },
                                                        icon: const Icon(Icons.print_rounded),
                                                        label: Text('Pratinjau & Cetak PDF', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                                      ),
                                                      const SizedBox(height: 10),
                                                      OutlinedButton.icon(
                                                        style: OutlinedButton.styleFrom(
                                                          foregroundColor: AppColors.emeraldPrimary,
                                                          side: const BorderSide(color: AppColors.emeraldPrimary),
                                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(16),
                                                          ),
                                                        ),
                                                        onPressed: () async {
                                                          Navigator.pop(ctx);
                                                          final messenger = ScaffoldMessenger.of(context);
                                                          try {
                                                            await UndanganPdfGenerator.generateAndDownload(
                                                              user: user,
                                                              invitation: p,
                                                            );
                                                          } catch (e) {
                                                            if (mounted) {
                                                              messenger.showSnackBar(
                                                                SnackBar(content: Text('Gagal mengunduh: $e'), backgroundColor: AppColors.danger),
                                                              );
                                                            }
                                                          }
                                                        },
                                                        icon: const Icon(Icons.download_rounded),
                                                        label: Text('Unduh / Simpan PDF (Bagikan)', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                                            label: Text(
                                              'Lihat / Unduh Undangan PDF (${user?.name ?? 'Jamaah'})',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (canManage) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            PopupMenuButton<String>(
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              icon: const Icon(
                                                Icons.more_vert_rounded,
                                                size: 20,
                                                color: AppColors.textSecondary,
                                              ),
                                              onSelected: (action) {
                                                if (action == 'edit') {
                                                  _openForm(item: p);
                                                } else if (action == 'delete') {
                                                  _confirmDelete(p);
                                                }
                                              },
                                              itemBuilder: (menuContext) => [
                                                PopupMenuItem(
                                                  value: 'edit',
                                                  child: Row(
                                                    children: [
                                                      const Icon(Icons.edit_rounded,
                                                          size: 18, color: AppColors.emeraldPrimary),
                                                      const SizedBox(width: 10),
                                                      Text('Edit', style: GoogleFonts.inter(fontSize: 14)),
                                                    ],
                                                  ),
                                                ),
                                                if (canDelete)
                                                  PopupMenuItem(
                                                    value: 'delete',
                                                    child: Row(
                                                      children: [
                                                        const Icon(Icons.delete_rounded,
                                                            size: 18, color: AppColors.danger),
                                                        const SizedBox(width: 10),
                                                        Text(
                                                          'Hapus',
                                                          style: GoogleFonts.inter(
                                                            fontSize: 14,
                                                            color: AppColors.danger,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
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
    );
  }
}
