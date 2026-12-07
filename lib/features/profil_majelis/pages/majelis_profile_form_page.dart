// ============================================================================
// MAJELIS PROFILE FORM PAGE — Edit Profil Majelis Ta'lim (Ketua & Super Admin)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../theme/app_theme.dart';
import '../domain/entities/majelis_profile_entity.dart';
import '../../beranda/providers/beranda_providers.dart';

class MajelisProfileFormPage extends ConsumerStatefulWidget {
  const MajelisProfileFormPage({super.key, this.profile});

  final MajelisProfile? profile;

  @override
  ConsumerState<MajelisProfileFormPage> createState() =>
      _MajelisProfileFormPageState();
}

class _MajelisProfileFormPageState
    extends ConsumerState<MajelisProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _mapLinkController;
  late final TextEditingController _imageUrlController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _titleController = TextEditingController(
        text: p?.title ?? "Majelis Ta'lim Raudhatul Jannah");
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _addressController = TextEditingController(text: p?.address ?? '');
    _phoneController = TextEditingController(text: p?.phone ?? '');
    _mapLinkController = TextEditingController(text: p?.mapLink ?? '');
    _imageUrlController = TextEditingController(text: p?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _mapLinkController.dispose();
    _imageUrlController.dispose();
    super.dispose();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final repository = ref.read(majelisProfileRepositoryProvider);
      await repository.updateProfile(
        id: widget.profile?.id ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        mapLink: _mapLinkController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
      );
      _showSnack('Profil majelis berhasil diperbarui.');
      ref.invalidate(majelisProfileProvider);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _showSnack(
        e is Failure ? e.message : 'Gagal memperbarui profil majelis.',
        isError: true,
      );
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil Majelis Ta\'lim'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Nama Majelis', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: "Contoh: Majelis Ta'lim Raudhatul Jannah",
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nama majelis wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Visi & Misi / Deskripsi', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Deskripsi, visi, dan misi majelis...',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Deskripsi wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Alamat Sekretariat', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Alamat lengkap sekretariat...',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Alamat wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            Text('Nomor Telepon / Kontak', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Contoh: 081234567890',
              ),
            ),
            const SizedBox(height: 16),
            Text('Link Google Maps (Peta)', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _mapLinkController,
              decoration: const InputDecoration(
                hintText: 'https://maps.google.com/...',
              ),
            ),
            const SizedBox(height: 16),
            Text('URL Gambar / Logo (Opsional)', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
