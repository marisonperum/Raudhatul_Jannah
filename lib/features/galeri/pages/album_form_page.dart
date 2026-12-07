// ============================================================================
// HALAMAN BUAT / EDIT ALBUM GALERI — Modern Islamic Gallery Documentation
// ============================================================================
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/error/failure.dart';
import '../../../services/cloudinary_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/nav_helper.dart';
import '../../auth/providers/auth_providers.dart';
import '../domain/entities/album_entity.dart';
import '../providers/galeri_providers.dart';

class AlbumFormPage extends ConsumerStatefulWidget {
  const AlbumFormPage({super.key, this.album});

  /// Jika tidak null, form berjalan pada mode edit.
  final AlbumItem? album;

  @override
  ConsumerState<AlbumFormPage> createState() => _AlbumFormPageState();
}

class _AlbumFormPageState extends ConsumerState<AlbumFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  XFile? _coverImage;
  String _coverUrl = '';
  String _category = 'Pengajian';
  String _visibility = 'Publik'; // Publik | Jamaah | Pengurus
  DateTime _eventDate = DateTime.now();
  bool _isSaving = false;

  bool get _isEditMode => widget.album != null;

  static const List<String> _categories = [
    'Pengajian',
    'Maulid Nabi',
    'Isra Mi\'raj',
    'Santunan',
    'Bakti Sosial',
    'Rapat',
    'Kerja Bakti',
    'Qurban',
    'Ramadhan',
    'Lainnya',
  ];

  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final album = widget.album;
    _titleController = TextEditingController(text: album?.title ?? '');
    _descriptionController = TextEditingController(text: album?.description ?? '');
    _locationController = TextEditingController(text: 'Masjid Raudhatul Jannah');
    _coverUrl = album?.coverUrl ?? '';

    _titleController.addListener(_updateState);
    _descriptionController.addListener(_updateState);
    _locationController.addListener(_updateState);
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_updateState);
    _descriptionController.removeListener(_updateState);
    _locationController.removeListener(_updateState);
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  String _pesanError(Object error) {
    if (error is Failure) return error.message;
    return 'Terjadi kesalahan. Periksa koneksi internet Anda.';
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _pickEventDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (dialogContext, child) => Theme(
        data: Theme.of(dialogContext).copyWith(
          colorScheme: Theme.of(dialogContext)
              .colorScheme
              .copyWith(primary: AppColors.emeraldPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _eventDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _pilihCover(ImageSource source) async {
    HapticFeedback.lightImpact();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _coverImage = picked);
    }
  }

  Future<void> _showCoverPickerSheet() async {
    HapticFeedback.lightImpact();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_rounded,
                color: AppColors.emeraldPrimary,
              ),
              title: Text('📷 Ambil Foto Sampul', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.emeraldPrimary,
              ),
              title: Text('🖼 Pilih dari Galeri', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) {
      await _pilihCover(source);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnackBar('Sesi berakhir, silakan masuk kembali.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      String finalCoverUrl = _coverUrl;
      if (_coverImage != null) {
        final publicId = await CloudinaryService.uploadImage(
          File(_coverImage!.path),
          folder: 'majelis/album_covers',
        );
        finalCoverUrl = CloudinaryService.optimizedUrl(publicId, width: 1200);
      }

      // Format deskripsi lengkap dengan metadata kustom
      final location = _locationController.text.trim();
      final dateStr = _formatDate(_eventDate);
      final metaDescription = description.isNotEmpty
          ? '$description\n\n[Kategori: $_category | Lokasi: $location | Tanggal: $dateStr | Akses: $_visibility]'
          : 'Dokumentasi kegiatan majelis.\n\n[Kategori: $_category | Lokasi: $location | Tanggal: $dateStr | Akses: $_visibility]';

      final repo = ref.read(albumRepositoryProvider);
      if (_isEditMode) {
        await repo.updateAlbum(
          id: widget.album!.id,
          title: title,
          description: metaDescription,
          coverUrl: finalCoverUrl,
        );
      } else {
        await repo.createAlbum(
          title: title,
          description: metaDescription,
          coverUrl: finalCoverUrl,
          createdBy: user.uid,
        );
      }

      ref.invalidate(albumsListProvider);
      if (!mounted) return;

      _showSuccessDialog();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSnackBar(_pesanError(error), isError: true);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                _isEditMode ? 'Album Diperbarui!' : 'Album Berhasil Dibuat!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Dokumentasi kegiatan majelis tersimpan rapi dan siap diisi foto kenangan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emeraldPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    Navigator.pop(context, true);
                  },
                  icon: const Icon(Icons.folder_open_rounded, size: 18),
                  label: Text('📂 Lihat Daftar Album', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${_months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final topPadding = MediaQuery.of(context).padding.top;

    final hasCover = _coverImage != null || _coverUrl.isNotEmpty;
    final albumsAsync = ref.watch(albumsListProvider);
    final totalAlbums = albumsAsync.valueOrNull?.length ?? 0;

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
            // Signature Emerald Hero Header
            Container(
              padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 18),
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
                              _isEditMode ? 'Edit Album Dokumentasi' : '📸 Buat Album Baru',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Simpan momen berharga kegiatan majelis dengan rapi dan mudah dicari.',
                              style: GoogleFonts.plusJakartaSans(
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
                  const SizedBox(height: 10),
                  // Mini Stats Row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.collections_bookmark_rounded, size: 14, color: AppColors.goldLuxury),
                            const SizedBox(width: 6),
                            Text(
                              'Total Album: $totalAlbums',
                              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        Container(width: 1, height: 16, color: Colors.white24),
                        Row(
                          children: [
                            const Icon(Icons.photo_library_rounded, size: 14, color: AppColors.goldSoft),
                            const SizedBox(width: 6),
                            Text(
                              'Dokumentasi Resmi',
                              style: GoogleFonts.plusJakartaSans(color: AppColors.goldSoft, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Form Body
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. AREA COVER ALBUM (Redesain Total)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ModernLabel(label: 'Foto Sampul (Cover) Album *'),
                            GestureDetector(
                              onTap: _isSaving ? null : _showCoverPickerSheet,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                width: double.infinity,
                                height: 180,
                                decoration: BoxDecoration(
                                  color: hasCover
                                      ? Colors.black
                                      : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: hasCover
                                        ? AppColors.emeraldPrimary
                                        : AppColors.goldLuxury.withValues(alpha: 0.5),
                                    width: hasCover ? 1.5 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    if (_coverImage != null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.file(
                                          File(_coverImage!.path),
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                      )
                                    else if (_coverUrl.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.network(
                                          _coverUrl,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                          errorBuilder: (_, __, ___) => const Center(
                                            child: Icon(Icons.broken_image_rounded, size: 40, color: AppColors.textSecondary),
                                          ),
                                        ),
                                      )
                                    else
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.add_photo_alternate_rounded,
                                              size: 36,
                                              color: AppColors.emeraldPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            'Pilih Foto Sampul Album',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: isDark ? Colors.white : AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Ukuran rekomendasi 16:9 agar tampilan album lebih menarik',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              OutlinedButton.icon(
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor: AppColors.emeraldPrimary,
                                                  side: const BorderSide(color: AppColors.emeraldPrimary),
                                                  visualDensity: VisualDensity.compact,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                ),
                                                onPressed: () => _pilihCover(ImageSource.camera),
                                                icon: const Icon(Icons.camera_alt_rounded, size: 14),
                                                label: Text('📷 Kamera', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700)),
                                              ),
                                              const SizedBox(width: 8),
                                              OutlinedButton.icon(
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor: AppColors.goldLuxury,
                                                  side: const BorderSide(color: AppColors.goldLuxury),
                                                  visualDensity: VisualDensity.compact,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                ),
                                                onPressed: () => _pilihCover(ImageSource.gallery),
                                                icon: const Icon(Icons.photo_library_rounded, size: 14),
                                                label: Text('🖼 Galeri', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),

                                    // Dark Overlay Controls when Cover Exists
                                    if (hasCover) ...[
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black.withValues(alpha: 0.6),
                                              Colors.transparent,
                                              Colors.black.withValues(alpha: 0.4),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 10,
                                        right: 10,
                                        child: CircleAvatar(
                                          radius: 18,
                                          backgroundColor: Colors.black54,
                                          child: IconButton(
                                            icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                                            onPressed: _showCoverPickerSheet,
                                            tooltip: 'Ganti Foto',
                                          ),
                                        ),
                                      ),
                                      if (_coverImage != null)
                                        Positioned(
                                          top: 10,
                                          left: 10,
                                          child: CircleAvatar(
                                            radius: 18,
                                            backgroundColor: Colors.red.shade900.withValues(alpha: 0.8),
                                            child: IconButton(
                                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 18),
                                              onPressed: () {
                                                HapticFeedback.lightImpact();
                                                setState(() => _coverImage = null);
                                              },
                                              tooltip: 'Hapus Foto Baru',
                                            ),
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 2. JUDUL ALBUM
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Judul Album Dokumentasi *'),
                          TextFormField(
                            controller: _titleController,
                            maxLength: 80,
                            textCapitalization: TextCapitalization.sentences,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Judul album wajib diisi.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Contoh: Maulid Nabi Muhammad SAW 1448 H',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                              prefixIcon: const Icon(Icons.collections_bookmark_rounded, color: AppColors.emeraldPrimary, size: 20),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 3. KATEGORI & TANGGAL KEGIATAN
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Kategori Kegiatan'),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                              children: _categories.map((cat) {
                                final isSelected = _category == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(cat),
                                    selected: isSelected,
                                    selectedColor: AppColors.emeraldPrimary,
                                    backgroundColor: inputBg,
                                    labelStyle: GoogleFonts.plusJakartaSans(
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      fontSize: 11.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(color: isSelected ? AppColors.emeraldPrimary : borderColor),
                                    ),
                                    onSelected: (selected) {
                                      HapticFeedback.selectionClick();
                                      setState(() => _category = cat);
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ModernLabel(label: 'Tanggal Kegiatan'),
                                    InkWell(
                                      onTap: _pickEventDate,
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: inputBg,
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: borderColor),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.emeraldPrimary),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _formatDate(_eventDate),
                                                style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ModernLabel(label: 'Akses Visibilitas'),
                                    DropdownButtonFormField<String>(
                                      initialValue: _visibility,
                                      style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary),
                                      decoration: InputDecoration(
                                        prefixIcon: Icon(
                                          _visibility == 'Publik'
                                              ? Icons.public_rounded
                                              : (_visibility == 'Jamaah' ? Icons.people_outline_rounded : Icons.lock_outline_rounded),
                                          color: AppColors.goldLuxury,
                                          size: 18,
                                        ),
                                        filled: true,
                                        fillColor: inputBg,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                                      ),
                                      dropdownColor: cardBg,
                                      items: const [
                                        DropdownMenuItem(value: 'Publik', child: Text('🌍 Publik')),
                                        DropdownMenuItem(value: 'Jamaah', child: Text('👥 Jamaah')),
                                        DropdownMenuItem(value: 'Pengurus', child: Text('🔒 Pengurus')),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) setState(() => _visibility = val);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 4. DESKRIPSI & LOKASI
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Lokasi Kegiatan'),
                          TextFormField(
                            controller: _locationController,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Contoh: Masjid Marison Wonosari / Aula Utama',
                              prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.emeraldPrimary, size: 20),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                            ),
                          ),

                          const SizedBox(height: 12),

                          _ModernLabel(label: 'Deskripsi / Catatan Dokumentasi'),
                          TextFormField(
                            controller: _descriptionController,
                            maxLength: 500,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              height: 1.4,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Ceritakan secara singkat isi dokumentasi album ini...',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                              prefixIcon: const Icon(Icons.notes_rounded, color: AppColors.emeraldPrimary, size: 20),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 5. LIVE ALBUM CARD PREVIEW
                      _AlbumCardPreview(
                        title: _titleController.text.trim(),
                        category: _category,
                        dateStr: _formatDate(_eventDate),
                        location: _locationController.text.trim(),
                        visibility: _visibility,
                        coverImage: _coverImage,
                        coverUrl: _coverUrl,
                        cardBg: cardBg,
                        borderColor: borderColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // STICKY BOTTOM PRIMARY ACTION
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          MediaQuery.of(context).viewInsets.bottom + 12,
        ),
        decoration: BoxDecoration(
          color: cardBg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
                    )
                  : const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(
                _isSaving
                    ? 'Menyimpan Album...'
                    : (_isEditMode ? '✨ Simpan Perubahan Album' : '✨ Buat Album Dokumentasi'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  letterSpacing: 0.3,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldLuxury,
                foregroundColor: Colors.black87,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _isSaving ? null : _simpan,
            ),
          ),
        ),
      ),
    );
  }
}

/// Helper Section Card Wrapper
class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.children,
    required this.bgColor,
    required this.borderColor,
  });

  final List<Widget> children;
  final Color bgColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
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
        children: children,
      ),
    );
  }
}

/// Helper Section Label
class _ModernLabel extends StatelessWidget {
  const _ModernLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Live Album Card Preview Component
class _AlbumCardPreview extends StatelessWidget {
  const _AlbumCardPreview({
    required this.title,
    required this.category,
    required this.dateStr,
    required this.location,
    required this.visibility,
    required this.coverImage,
    required this.coverUrl,
    required this.cardBg,
    required this.borderColor,
  });

  final String title;
  final String category;
  final String dateStr;
  final String location;
  final String visibility;
  final XFile? coverImage;
  final String coverUrl;
  final Color cardBg;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayTitle = title.isEmpty ? 'Maulid Nabi Muhammad SAW 1448 H' : title;
    final displayLocation = location.isEmpty ? 'Masjid Marison Wonosari' : location;

    Widget? coverPreview;
    if (coverImage != null) {
      coverPreview = Image.file(File(coverImage!.path), fit: BoxFit.cover, width: double.infinity, height: 130);
    } else if (coverUrl.isNotEmpty) {
      coverPreview = Image.network(coverUrl, fit: BoxFit.cover, width: double.infinity, height: 130);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.preview_rounded, size: 16, color: AppColors.goldLuxury),
              const SizedBox(width: 8),
              Text(
                'PREVIEW KARTU ALBUM GALERI',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.goldLuxury,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cover Header
                Container(
                  height: 130,
                  width: double.infinity,
                  color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (coverPreview != null)
                        coverPreview
                      else
                        Center(
                          child: Icon(
                            Icons.photo_library_outlined,
                            size: 40,
                            color: AppColors.emeraldPrimary.withValues(alpha: 0.5),
                          ),
                        ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            category,
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.goldSoft,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            visibility,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content Padding
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.emeraldPrimary),
                          const SizedBox(width: 4),
                          Text(
                            dateStr,
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.emeraldPrimary),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              displayLocation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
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
