// ============================================================================
// PERPUSTAKAAN DIGITAL SCREEN — Catalogue & Reader Hub (Nuansa Premium Islami)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/agenda/providers/agenda_providers.dart' show canManageContent, canDeleteContent;
import '../features/auth/providers/auth_providers.dart';
import '../features/perpustakaan/domain/entities/perpustakaan_entity.dart';
import '../features/perpustakaan/pages/perpustakaan_form_page.dart';
import '../features/perpustakaan/providers/perpustakaan_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';
import 'pdf_reader_screen.dart';

class PerpustakaanScreen extends ConsumerStatefulWidget {
  const PerpustakaanScreen({super.key});

  @override
  ConsumerState<PerpustakaanScreen> createState() => _PerpustakaanScreenState();
}

class _PerpustakaanScreenState extends ConsumerState<PerpustakaanScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _categoryFilters = const [
    {'value': 'semua', 'label': 'Semua Kitab'},
    {'value': 'maulid', 'label': 'Maulid'},
    {'value': 'yasin_tahlil', 'label': 'Yasin & Tahlil'},
    {'value': 'istighosah', 'label': 'Istighosah'},
    {'value': 'buku_kajian', 'label': 'Buku Kajian'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openReader(PdfBookEntity book) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfReaderScreen(book: book),
      ),
    );
  }

  void _deleteBook(PdfBookEntity book) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Kitab?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Apakah Anda yakin ingin menghapus "${book.title}" dari perpustakaan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final repo = ref.read(perpustakaanRepositoryProvider);
      await repo.deleteBook(id: book.id, fileId: book.fileId);
      ref.invalidate(perpustakaanBooksProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kitab berhasil dihapus dari perpustakaan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus kitab: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final booksAsync = ref.watch(perpustakaanBooksProvider);
    final selectedCategory = ref.watch(selectedBookCategoryProvider);
    final canManage = canManageContent(user);
    final canDelete = canDeleteContent(user);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      floatingActionButton: null, // Floating button bawah dihapus
      body: Column(
        children: [
          // ==================================================================
          // HEADER PREMIUM ISLAMI (Tinggi, Mewah, & Glassmorphism)
          // ==================================================================
          Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF021B18),
                  Color(0xFF04302A),
                  AppColors.emeraldDark,
                  Color(0xFF0D685C),
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Action Bar: [Kembali] | Judul | [+ Tambah (Header Kanan)]
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                      onPressed: () => smartBack(context),
                      tooltip: 'Kembali',
                    ),
                    Text(
                      'Perpustakaan Digital',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (canManage)
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const PerpustakaanFormPage()),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.goldLuxury.withValues(alpha: 0.25),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.goldLuxury,
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.goldLuxury.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: AppColors.goldSoft,
                              size: 20,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 36),
                  ],
                ),
                const SizedBox(height: 6),
                // Subtitle Salam Islami
                Center(
                  child: Text(
                    'Kumpulan Kitab dan Amaliyah Warga',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.goldSoft,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar Premium (Solid White Capsule + Dark High Contrast Text)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.goldLuxury.withValues(alpha: 0.5),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => ref.read(bookSearchQueryProvider.notifier).state = val,
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF042E28),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari kitab, judul Arab, atau amalan...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.emeraldPrimary, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear_rounded, color: Colors.grey.shade700, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(bookSearchQueryProvider.notifier).state = '';
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Filter Kategori Chips
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categoryFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categoryFilters[index];
                      final isSelected = selectedCategory == cat['value'];

                      return GestureDetector(
                        onTap: () {
                          ref.read(selectedBookCategoryProvider.notifier).state = cat['value']!;
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.goldLuxury : Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected ? AppColors.goldSoft : Colors.white.withValues(alpha: 0.25),
                              width: 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.goldLuxury.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            cat['label']!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF042E28) : Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ==================================================================
          // KATALOG KITAB LIST (Card Kitab Premium)
          // ==================================================================
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(perpustakaanBooksProvider),
              child: booksAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.emeraldPrimary)),
                error: (err, _) => Center(
                  child: Text('Gagal memuat perpustakaan: $err', style: GoogleFonts.plusJakartaSans()),
                ),
                data: (books) {
                  if (books.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 50),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldPrimary.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.menu_book_rounded, size: 56, color: AppColors.emeraldPrimary),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Belum Ada Kitab Tersedia',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Belum ada kitab yang sesuai dengan pencarian atau kategori ini.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary, fontSize: 13),
                        ),
                        if (canManage) ...[
                          const SizedBox(height: 20),
                          Center(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.goldLuxury,
                                foregroundColor: Colors.black87,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const PerpustakaanFormPage()),
                                );
                              },
                              icon: const Icon(Icons.add_rounded),
                              label: Text('Tambah Kitab', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];

                      return _KitabCardPremium(
                        book: book,
                        isDark: isDark,
                        canManage: canManage,
                        canDelete: canDelete,
                        onRead: () => _openReader(book),
                        onDelete: () => _deleteBook(book),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET CARD KITAB PREMIUM ISLAMI
// ============================================================================
class _KitabCardPremium extends StatefulWidget {
  final PdfBookEntity book;
  final bool isDark;
  final bool canManage;
  final bool canDelete;
  final VoidCallback onRead;
  final VoidCallback onDelete;

  const _KitabCardPremium({
    required this.book,
    required this.isDark,
    required this.canManage,
    required this.canDelete,
    required this.onRead,
    required this.onDelete,
  });

  @override
  State<_KitabCardPremium> createState() => _KitabCardPremiumState();
}

class _KitabCardPremiumState extends State<_KitabCardPremium> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          gradient: widget.isDark
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xFFFFFDF8)],
                ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.goldLuxury.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: widget.isDark ? 0.2 : 0.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: InkWell(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onRead();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Icon Kitab | Judul & Nama Arab | Popup Actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Kitab Premium (Ivory Circle + Gold Border + Glow)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF5),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.goldLuxury,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldLuxury.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        color: AppColors.emeraldPrimary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Judul & Nama Arab
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.book.title,
                            style: GoogleFonts.poppins(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: widget.isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          if (widget.book.arabicTitle.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              widget.book.arabicTitle,
                              style: GoogleFonts.amiri(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldLuxury,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Action Popup for Pengurus / Ketua / Admin
                    if (widget.canManage && !widget.book.isLocal)
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.textSecondary),
                        onSelected: (val) {
                          if (val == 'edit') {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PerpustakaanFormPage(book: widget.book),
                              ),
                            );
                          } else if (val == 'delete' && widget.canDelete) {
                            widget.onDelete();
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: Text('Edit Info')),
                          if (widget.canDelete)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus Kitab', style: TextStyle(color: Colors.red)),
                            ),
                        ],
                      ),
                  ],
                ),

                // Deskripsi Singkat
                if (widget.book.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    widget.book.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Bottom Row: Kategori Chip & Tombol Outline Baca Kitab
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.emeraldPrimary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        PdfBookEntity.categoryLabel(widget.book.category),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emeraldPrimary,
                        ),
                      ),
                    ),

                    // Tombol Outline Premium "Baca Kitab →"
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.goldLuxury.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.goldLuxury,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Baca Kitab',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldLuxury,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: AppColors.goldLuxury,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
