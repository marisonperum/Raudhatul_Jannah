// ============================================================================
// HALAMAN UNGGAH FOTO KE ALBUM — Cloudinary + Appwrite `galleries`
// ============================================================================
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/error/failure.dart';
import '../../../services/cloudinary_service.dart';
import '../../../theme/app_theme.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/galeri_providers.dart';

class GalleryUploadPage extends ConsumerStatefulWidget {
  const GalleryUploadPage({super.key, required this.albumId});

  final String albumId;

  @override
  ConsumerState<GalleryUploadPage> createState() => _GalleryUploadPageState();
}

class _GalleryUploadPageState extends ConsumerState<GalleryUploadPage> {
  final TextEditingController _titleController = TextEditingController();
  XFile? _image;
  bool _isUploading = false;

  @override
  void dispose() {
    _titleController.dispose();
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
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  Future<void> _pilihGambar() async {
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
              title: const Text('Ambil dari Kamera'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.emeraldPrimary,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _image = picked);
    }
  }

  Future<void> _unggah() async {
    final judul = _titleController.text.trim();
    if (judul.isEmpty) {
      _showSnackBar('Judul foto wajib diisi.', isError: true);
      return;
    }
    if (_image == null) {
      _showSnackBar('Pilih gambar terlebih dahulu.', isError: true);
      return;
    }
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnackBar('Sesi berakhir, silakan masuk kembali.', isError: true);
      return;
    }

    setState(() => _isUploading = true);
    try {
      final publicId = await CloudinaryService.uploadImage(
        File(_image!.path),
        folder: 'majelis/galeri',
      );
      await ref.read(galleryRepositoryProvider).createGalleryItem(
            albumId: widget.albumId,
            title: judul,
            imageUrl: CloudinaryService.optimizedUrl(publicId, width: 1200),
            uploadedBy: user.name,
            createdBy: user.uid,
          );
      ref.invalidate(galleryByAlbumProvider(widget.albumId));
      if (!mounted) return;
      Navigator.pop(context, true);
      _showSnackBar('Foto berhasil diunggah ke album.', isError: false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      _showSnackBar(_pesanError(error), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.emeraldPrimary,
        foregroundColor: Colors.white,
        title: Text(
          'Unggah Foto ke Album',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _isUploading ? null : _pilihGambar,
                  child: Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.goldLuxury.withValues(alpha: 0.4),
                      ),
                    ),
                    child: _image == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_photo_alternate_rounded,
                                size: 48,
                                color: AppColors.emeraldPrimary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ketuk untuk memilih gambar',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(
                              File(_image!.path),
                              width: double.infinity,
                              height: 220,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Judul / Keterangan Foto',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  enabled: !_isUploading,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Pembukaan Acara Utama',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isUploading ? null : _unggah,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldLuxury,
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.cloud_upload_rounded),
                    label: Text(
                      'Unggah Foto',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isUploading)
            Positioned.fill(
              child: Container(
                color: Colors.black45,
                child: Center(
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(
                              color: AppColors.emeraldPrimary),
                          const SizedBox(height: 16),
                          Text('Mengunggah foto...',
                              style:
                                  GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
