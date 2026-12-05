// ============================================================================
// HALAMAN BUAT / EDIT ALBUM GALERI — Appwrite `albums` + Cloudinary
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

  XFile? _coverImage;
  String _coverUrl = '';
  bool _isSaving = false;

  bool get _isEditMode => widget.album != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.album?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.album?.description ?? '');
    _coverUrl = widget.album?.coverUrl ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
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

  Future<void> _pilihCover() async {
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
      setState(() => _coverImage = picked);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnackBar('Sesi berakhir, silakan masuk kembali.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      String finalCoverUrl = _coverUrl;
      if (_coverImage != null) {
        final publicId = await CloudinaryService.uploadImage(
          File(_coverImage!.path),
          folder: 'majelis/album_covers',
        );
        finalCoverUrl = CloudinaryService.optimizedUrl(publicId, width: 1200);
      }

      final repo = ref.read(albumRepositoryProvider);
      if (_isEditMode) {
        await repo.updateAlbum(
          id: widget.album!.id,
          title: title,
          description: description,
          coverUrl: finalCoverUrl,
        );
      } else {
        await repo.createAlbum(
          title: title,
          description: description,
          coverUrl: finalCoverUrl,
          createdBy: user.uid,
        );
      }

      ref.invalidate(albumsListProvider);
      if (!mounted) return;
      Navigator.pop(context, true);
      _showSnackBar(
        _isEditMode ? 'Album berhasil diperbarui.' : 'Album baru berhasil dibuat.',
        isError: false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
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
          _isEditMode ? 'Edit Album' : 'Buat Album Baru',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Cover picker
                GestureDetector(
                  onTap: _isSaving ? null : _pilihCover,
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.goldLuxury.withValues(alpha: 0.4),
                      ),
                    ),
                    child: _coverImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(
                              File(_coverImage!.path),
                              fit: BoxFit.cover,
                            ),
                          )
                        : _coverUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  _coverUrl,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add_photo_alternate_rounded,
                                    size: 48,
                                    color: AppColors.emeraldPrimary,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Pilih Foto Sampul (Cover) Album',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Judul Album',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Judul wajib diisi' : null,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Maulid Nabi Muhammad SAW 1448H',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Deskripsi Album',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !_isSaving,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Keterangan singkat mengenai album ini...',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _simpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldLuxury,
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      _isEditMode ? 'Simpan Perubahan' : 'Buat Album',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isSaving)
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
                          Text('Menyimpan album...',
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
