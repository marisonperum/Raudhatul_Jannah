import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/error/failure.dart';
import '../../../theme/app_theme.dart';
import '../../agenda/providers/agenda_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../domain/entities/pengumuman_entity.dart';

/// Form tambah/edit pengumuman & undangan PDF. [item] != null berarti mode edit.
class PengumumanFormPage extends ConsumerStatefulWidget {
  const PengumumanFormPage({super.key, this.item});

  final PengumumanItem? item;

  @override
  ConsumerState<PengumumanFormPage> createState() => _PengumumanFormPageState();
}

class _PengumumanFormPageState extends ConsumerState<PengumumanFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  bool _isUndangan = false;
  String _targetBlok = 'Semua Blok';
  bool _isSaving = false;

  bool get _isEdit => widget.item != null;

  final List<String> _blokOptions = [
    'Semua Blok',
    'Blok A',
    'Blok B',
    'Blok C',
    'Blok D',
    'Blok E',
    'Blok F',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    _contentController = TextEditingController(text: widget.item?.content ?? '');
    _isUndangan = widget.item?.isUndangan ?? false;
    _targetBlok = widget.item?.targetBlok ?? 'Semua Blok';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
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

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnack('Sesi berakhir, silakan masuk kembali.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repository = ref.read(pengumumanRepositoryProvider);
      final title = _titleController.text.trim();
      final content = _contentController.text.trim();

      if (_isEdit) {
        await repository.updateAnnouncement(
          widget.item!.id,
          title: title,
          content: content,
          isUndangan: _isUndangan,
          targetBlok: _targetBlok,
        );
        _showSnack('Pengumuman / Undangan berhasil diperbarui.');
      } else {
        await repository.createAnnouncement(
          title: title,
          content: content,
          createdBy: user.uid,
          isUndangan: _isUndangan,
          targetBlok: _targetBlok,
        );
        _showSnack('Pengumuman / Undangan berhasil ditambahkan.');
      }
      ref.invalidate(pengumumanListProvider);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _showSnack(
        e is Failure ? e.message : 'Gagal menyimpan pengumuman.',
        isError: true,
      );
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: AppColors.emeraldPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEdit ? 'Edit Pengumuman / Undangan' : 'Tambah Pengumuman / Undangan',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Toggle Undangan Resmi Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isUndangan ? AppColors.goldLuxury : const Color(0xFFE2E8F0),
                  width: _isUndangan ? 2 : 1,
                ),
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
                      Row(
                        children: [
                          Icon(
                            Icons.article_rounded,
                            color: _isUndangan ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Jadikan Undangan Resmi (PDF)',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Generate surat undangan formal untuk jamaah',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _isUndangan,
                        activeThumbColor: AppColors.goldLuxury,
                        onChanged: (val) => setState(() => _isUndangan = val),
                      ),
                    ],
                  ),
                  if (_isUndangan) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1),
                    ),
                    Text(
                      'Target Wilayah / Blok Penerima',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _targetBlok,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.lightBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: _blokOptions
                          .map((blok) => DropdownMenuItem(
                                value: blok,
                                child: Text(blok, style: GoogleFonts.inter(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _targetBlok = val);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Judul / Perihal',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              style: GoogleFonts.inter(fontSize: 14),
              decoration: InputDecoration(
                hintText: _isUndangan ? 'Cth: Undangan Pengajian Akbar' : 'Masukkan judul pengumuman',
                hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.lightCard,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.2)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: AppColors.emeraldPrimary),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Isi Surat / Pengumuman',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _contentController,
              maxLines: 8,
              minLines: 5,
              textCapitalization: TextCapitalization.sentences,
              style: GoogleFonts.inter(fontSize: 14, height: 1.5),
              decoration: InputDecoration(
                hintText: 'Tulis isi pengumuman atau detail acara di sini...',
                hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.lightCard,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.2)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: AppColors.emeraldPrimary),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Isi pengumuman tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan Pengumuman / Undangan',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
