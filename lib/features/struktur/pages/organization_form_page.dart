// ============================================================================
// FORM TAMBAH / EDIT ANGGOTA STRUKTUR ORGANISASI — Appwrite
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
import '../../beranda/providers/beranda_providers.dart';
import '../domain/entities/organization_member_entity.dart';

class OrganizationFormPage extends ConsumerStatefulWidget {
  const OrganizationFormPage({super.key, this.member});

  final OrganizationMember? member;

  @override
  ConsumerState<OrganizationFormPage> createState() => _OrganizationFormPageState();
}

class _OrganizationFormPageState extends ConsumerState<OrganizationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _positionController;
  late final TextEditingController _orderController;

  String _category = 'Inti';
  File? _photoFile;
  String _photoUrl = '';
  bool _isSaving = false;

  bool get _isEdit => widget.member != null;

  static const List<String> _categories = ['Pembina', 'Inti', 'Bidang'];

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _nameController = TextEditingController(text: m?.name ?? '');
    _positionController = TextEditingController(text: m?.position ?? '');
    _orderController = TextEditingController(text: (m?.sortingOrder ?? 10).toString());
    _category = m?.category ?? 'Inti';
    _photoUrl = m?.photoUrl ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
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

  Future<void> _pickPhoto(ImageSource source) async {
    HapticFeedback.lightImpact();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _photoFile = File(picked.path));
    }
  }

  Future<void> _showPhotoPickerSheet() async {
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
              leading: const Icon(Icons.photo_camera_rounded, color: AppColors.emeraldPrimary),
              title: Text('Kamera', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.emeraldPrimary),
              title: Text('Galeri Foto', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) {
      await _pickPhoto(source);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      String finalPhotoUrl = _photoUrl;
      if (_photoFile != null) {
        final publicId = await CloudinaryService.uploadImage(
          _photoFile!,
          folder: 'majelis/struktur',
        );
        finalPhotoUrl = CloudinaryService.optimizedUrl(publicId, width: 800);
      }

      final repo = ref.read(organizationRepositoryProvider);
      final name = _nameController.text.trim();
      final position = _positionController.text.trim();
      final sortingOrder = int.tryParse(_orderController.text.trim()) ?? 10;

      if (_isEdit) {
        await repo.updateMember(
          widget.member!.id,
          name: name,
          position: position,
          category: _category,
          photoUrl: finalPhotoUrl,
          sortingOrder: sortingOrder,
        );
        _showSnack('Anggota struktur berhasil diperbarui.');
      } else {
        await repo.createMember(
          name: name,
          position: position,
          category: _category,
          photoUrl: finalPhotoUrl,
          sortingOrder: sortingOrder,
        );
        _showSnack('Anggota struktur berhasil ditambahkan.');
      }

      ref.invalidate(organizationMembersProvider);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSnack(e is Failure ? e.message : 'Gagal menyimpan anggota struktur.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final topPadding = MediaQuery.of(context).padding.top;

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
              child: Row(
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
                          _isEdit ? 'Edit Anggota Struktur' : 'Tambah Anggota Struktur',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Kelola pimpinan, pengurus, dan koordinator majelis',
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
                      // Photo Picker Card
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
                            const _ModernLabel(label: 'Foto Profil Pengurus (Opsional)'),
                            Center(
                              child: GestureDetector(
                                onTap: _isSaving ? null : _showPhotoPickerSheet,
                                child: Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.emeraldPrimary, width: 2),
                                  ),
                                  child: ClipOval(
                                    child: _photoFile != null
                                        ? Image.file(_photoFile!, fit: BoxFit.cover)
                                        : (_photoUrl.isNotEmpty
                                            ? Image.network(
                                                _photoUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, size: 44, color: AppColors.emeraldPrimary),
                                              )
                                            : const Icon(Icons.add_a_photo_rounded, size: 36, color: AppColors.emeraldPrimary)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Name & Position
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
                            const _ModernLabel(label: 'Nama Lengkap & Gelar *'),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                              validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                              decoration: InputDecoration(
                                hintText: 'Contoh: Ustadzah Hj. Khadijah, Lc.',
                                prefixIcon: const Icon(Icons.person_rounded, color: AppColors.emeraldPrimary, size: 20),
                                filled: true,
                                fillColor: inputBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const _ModernLabel(label: 'Jabatan / Posisi *'),
                            TextFormField(
                              controller: _positionController,
                              textCapitalization: TextCapitalization.words,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                              validator: (v) => v == null || v.trim().isEmpty ? 'Jabatan wajib diisi' : null,
                              decoration: InputDecoration(
                                hintText: 'Contoh: Ketua Majelis / Sekretaris Utama',
                                prefixIcon: const Icon(Icons.badge_rounded, color: AppColors.emeraldPrimary, size: 20),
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
                      ),

                      const SizedBox(height: 12),

                      // Category & Sorting Order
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
                            const _ModernLabel(label: 'Kategori Struktur'),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _categories.map((cat) {
                                  final isSelected = _category == cat;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(cat),
                                      selected: isSelected,
                                      selectedColor: AppColors.goldLuxury,
                                      backgroundColor: inputBg,
                                      labelStyle: GoogleFonts.plusJakartaSans(
                                        color: isSelected ? Colors.black87 : AppColors.textSecondary,
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(color: isSelected ? AppColors.goldLuxury : borderColor),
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
                            const _ModernLabel(label: 'Urutan Tampil (Sorting Order)'),
                            TextFormField(
                              controller: _orderController,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: '1 (Paling atas), 10, 20...',
                                prefixIcon: const Icon(Icons.sort_rounded, color: AppColors.emeraldPrimary, size: 20),
                                filled: true,
                                fillColor: inputBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                              ),
                            ),
                          ],
                        ),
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
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_rounded, size: 18),
              label: Text(
                _isSaving
                    ? 'Menyimpan...'
                    : (_isEdit ? 'Simpan Perubahan Struktur' : 'Tambah Anggota Struktur'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  letterSpacing: 0.3,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _isSaving ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}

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
