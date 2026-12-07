// ============================================================================
// PERPUSTAKAAN FORM PAGE — Unggah / Edit Kitab PDF (Nuansa Premium Islami)
// ============================================================================
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../features/auth/providers/auth_providers.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/nav_helper.dart';
import '../domain/entities/perpustakaan_entity.dart';
import '../providers/perpustakaan_providers.dart';

class PerpustakaanFormPage extends ConsumerStatefulWidget {
  final PdfBookEntity? book;

  const PerpustakaanFormPage({super.key, this.book});

  @override
  ConsumerState<PerpustakaanFormPage> createState() => _PerpustakaanFormPageState();
}

class _PerpustakaanFormPageState extends ConsumerState<PerpustakaanFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _arabicTitleController;
  late final TextEditingController _descriptionController;

  String _selectedCategory = 'maulid';
  String? _selectedFilePath;
  String? _selectedFileName;
  int _selectedFileSize = 0;
  bool _isUploading = false;

  final List<Map<String, dynamic>> _categories = const [
    {'value': 'maulid', 'label': 'Maulid', 'icon': '📚'},
    {'value': 'yasin_tahlil', 'label': 'Yasin & Tahlil', 'icon': '📖'},
    {'value': 'istighosah', 'label': 'Istighosah', 'icon': '🤲'},
    {'value': 'buku_kajian', 'label': 'Buku Kajian', 'icon': '🕌'},
    {'value': 'lainnya', 'label': 'Lainnya', 'icon': '📜'},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book?.title ?? '');
    _arabicTitleController = TextEditingController(text: widget.book?.arabicTitle ?? '');
    _descriptionController = TextEditingController(text: widget.book?.description ?? '');
    if (widget.book != null) {
      _selectedCategory = widget.book!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _arabicTitleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPdfFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (files.isNotEmpty && files.first.path != null) {
      final file = File(files.first.path!);
      final length = await file.length();

      setState(() {
        _selectedFilePath = files.first.path;
        _selectedFileName = files.first.name;
        _selectedFileSize = length;
      });
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  void _showSuccessModal(PdfBookEntity book) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.emeraldPrimary, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              'Kitab Berhasil Ditambahkan',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Nama Kitab:', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                      Expanded(
                        child: Text(
                          book.title,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Kategori:', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                      Text(
                        PdfBookEntity.categoryLabel(book.category),
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.emeraldPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldLuxury,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: Text('Kembali ke Perpustakaan', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final isEdit = widget.book != null;
    if (!isEdit && _selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih berkas PDF terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final user = ref.read(authStateProvider).valueOrNull;
      final repo = ref.read(perpustakaanRepositoryProvider);

      if (isEdit) {
        await repo.updateBook(
          id: widget.book!.id,
          title: _titleController.text.trim(),
          arabicTitle: _arabicTitleController.text.trim(),
          category: _selectedCategory,
          description: _descriptionController.text.trim(),
        );
        ref.invalidate(perpustakaanBooksProvider);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Informasi kitab berhasil diperbarui.')),
          );
        }
      } else {
        final newBook = await repo.uploadBook(
          title: _titleController.text.trim(),
          arabicTitle: _arabicTitleController.text.trim(),
          category: _selectedCategory,
          description: _descriptionController.text.trim(),
          filePath: _selectedFilePath!,
          createdBy: user?.uid ?? '',
        );
        ref.invalidate(perpustakaanBooksProvider);

        if (mounted) {
          _showSuccessModal(newBook);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan kitab: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.book != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ================================================================
            // HEADER PREMIUM ISLAMI
            // ================================================================
            Container(
              padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF021B18),
                    Color(0xFF04302A),
                    Color(0xFF08483E),
                    AppColors.emeraldDark,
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
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                        onPressed: () => smartBack(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isEdit ? 'Edit Info Kitab' : 'Unggah Kitab Baru',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tambahkan kitab dan amaliyah ke perpustakaan digital',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ================================================================
            // FORM CARD SINGLE ENTERPRISE
            // ================================================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.goldLuxury.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_stories_rounded, color: AppColors.emeraldPrimary, size: 22),
                          const SizedBox(width: 10),
                          Text(
                            'Informasi Kitab',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Field: Judul Kitab
                      Text(
                        'Judul Kitab / Buku',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _titleController,
                        style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: 'Contoh: Maulid Diba / Aqidatul Awam',
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Judul wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Field: Judul Arab Istimewa
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: AppColors.goldLuxury, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Judul Arab (Opsional)',
                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF5),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
                        ),
                        child: TextFormField(
                          controller: _arabicTitleController,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.goldLuxury,
                          ),
                          decoration: InputDecoration(
                            hintText: 'مولد الديبعي',
                            hintStyle: GoogleFonts.amiri(color: Colors.grey.shade400, fontSize: 16),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Field: Dropdown Kategori
                      Text(
                        'Kategori Kitab',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                        items: _categories
                            .map((c) => DropdownMenuItem(
                                  value: c['value'] as String,
                                  child: Row(
                                    children: [
                                      Text(c['icon'] as String, style: const TextStyle(fontSize: 16)),
                                      const SizedBox(width: 10),
                                      Text(
                                        c['label'] as String,
                                        style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      ),
                      const SizedBox(height: 16),

                      // Field: Deskripsi Kitab
                      Text(
                        'Deskripsi / Catatan Kitab',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jelaskan isi kitab, pengarang, manfaat, atau amalan yang terkandung.',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        style: GoogleFonts.plusJakartaSans(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Tuliskan deskripsi pengarang, keutamaan, atau amalan...',
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ================================================================
            // AREA UPLOAD PDF FOKUS UTAMA
            // ================================================================
            if (!isEdit)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih Berkas Kitab PDF',
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickPdfFile,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF5),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.goldLuxury,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.goldLuxury.withValues(alpha: 0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _selectedFileName == null
                            ? Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.goldLuxury.withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.picture_as_pdf_rounded,
                                      color: AppColors.emeraldPrimary,
                                      size: 36,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Pilih Kitab PDF',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.emeraldPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Ketuk atau pilih berkas .pdf dari penyimpanan HP',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.green,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedFileName!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Ukuran: ${_formatFileSize(_selectedFileSize)} • ✓ Siap Diunggah',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.emeraldPrimary),
                                    tooltip: 'Ganti File',
                                    onPressed: _pickPdfFile,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // ================================================================
            // TOMBOL UNGGAH PREMIUM (Full Width Gradient Gold Button)
            // ================================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.goldLuxury, Color(0xFFB8860B)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goldLuxury.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: _isUploading ? null : _submit,
                  icon: _isUploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 22),
                  label: Text(
                    _isUploading
                        ? 'Mengunggah Ke Server...'
                        : (isEdit ? 'Simpan Perubahan' : '☁ Unggah ke Perpustakaan'),
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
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
