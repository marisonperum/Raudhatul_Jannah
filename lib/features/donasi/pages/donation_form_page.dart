// ============================================================================
// FORM DONASI — input donasi jamaah ke program (status awal: menunggu).
// Mendukung mode "Hamba Allah" (nama disembunyikan dari publik) dan
// unggahan foto bukti transfer (Cloudinary).
// ============================================================================
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_config.dart';
import '../../../services/cloudinary_service.dart';
import '../../../theme/app_theme.dart';
import '../../auth/providers/auth_providers.dart';
import '../../kas/providers/kas_providers.dart' show creatorTeamsFor;
import '../domain/entities/donation_entities.dart';
import '../providers/donasi_providers.dart';

class DonationFormPage extends ConsumerStatefulWidget {
  const DonationFormPage({super.key, required this.program});

  final DonationProgram program;

  @override
  ConsumerState<DonationFormPage> createState() => _DonationFormPageState();
}

class _DonationFormPageState extends ConsumerState<DonationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _donorNameController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late DateTime _donationDate;
  bool _isSaving = false;
  bool _isAnonymous = false;
  File? _proofFile;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider).valueOrNull;
    _donorNameController =
        TextEditingController(text: user?.name ?? 'Hamba Allah');
    _amountController = TextEditingController();
    _noteController = TextEditingController();
    final now = DateTime.now();
    _donationDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _donorNameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static double? _parseAmount(String raw) {
    final normalized = raw.trim().replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalized);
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _donationDate,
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
      setState(() {
        _donationDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickProof() async {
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
      setState(() => _proofFile = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = _parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      _showSnackBar('Nominal donasi harus angka lebih dari 0.', isError: true);
      return;
    }

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnackBar('Sesi berakhir. Silakan login kembali.', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      String? proofImage;
      if (_proofFile != null) {
        proofImage = await CloudinaryService.uploadImage(
          _proofFile!,
          folder: '${AppConfig.cloudinaryBaseFolder}/donasi',
        );
      }

      await ref.read(donationRepositoryProvider).createDonation(
            programId: widget.program.id,
            donorName: _donorNameController.text.trim(),
            amount: amount,
            donationDate: _donationDate,
            note: _noteController.text.trim(),
            createdBy: user.name,
            creatorTeams: creatorTeamsFor(user),
            isAnonymous: _isAnonymous,
            proofImage: proofImage ?? '',
          );

      ref.invalidate(donationsByProgramProvider(widget.program.id));

      if (!mounted) return;
      Navigator.of(context).pop();
      _showSnackBar(
        'Donasi tercatat, menunggu verifikasi pengurus.',
        isError: false,
      );
    } catch (error) {
      _showSnackBar(
        'Gagal menyimpan donasi: ${AuthController.errorMessage(error)}',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.inter(),
      prefixIcon: Icon(icon, color: AppColors.emeraldPrimary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.emeraldPrimary),
      ),
      filled: true,
      fillColor: AppColors.lightBg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final program = widget.program;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: AppColors.emeraldPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Form Donasi',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        color: AppColors.emeraldPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            program.title,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Target: ${_formatRupiahShort(program.targetAmount)}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data Donatur',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _donorNameController,
                        textCapitalization: TextCapitalization.words,
                        style: GoogleFonts.inter(),
                        decoration: _inputDecoration(
                          'Nama Donatur',
                          Icons.person_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama donatur tidak boleh kosong.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: GoogleFonts.inter(),
                        decoration: _inputDecoration(
                          'Nominal Donasi (Rp)',
                          Icons.payments_rounded,
                        ).copyWith(hintText: 'Contoh: 100000'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nominal donasi tidak boleh kosong.';
                          }
                          final parsed = _parseAmount(value);
                          if (parsed == null || parsed <= 0) {
                            return 'Nominal donasi harus angka lebih dari 0.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: _inputDecoration(
                            'Tanggal Donasi',
                            Icons.calendar_today_rounded,
                          ),
                          child: Text(
                            _formatDate(_donationDate),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        style: GoogleFonts.inter(),
                        decoration: _inputDecoration(
                          'Catatan (Opsional)',
                          Icons.sticky_note_2_outlined,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.visibility_off_rounded,
                          color: AppColors.emeraldPrimary,
                        ),
                        title: Text(
                          'Sembunyikan nama saya (Hamba Allah)',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Nama asli tetap terlihat oleh pengurus & ketua.',
                          style: GoogleFonts.inter(fontSize: 12),
                        ),
                        value: _isAnonymous,
                        activeThumbColor: AppColors.emeraldPrimary,
                        onChanged: (val) => setState(() => _isAnonymous = val),
                      ),
                      const SizedBox(height: 14),
                      _ProofPicker(
                        file: _proofFile,
                        onPick: _pickProof,
                        onRemove: _proofFile == null
                            ? null
                            : () => setState(() => _proofFile = null),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.goldLuxury.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: AppColors.goldLuxury,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Donasi akan diverifikasi pengurus/ketua '
                                'sebelum masuk ke program.',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.volunteer_activism_rounded),
                          label: Text(
                            _isSaving ? 'Menyimpan...' : 'Kirim Donasi',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.emeraldPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _isSaving ? null : _save,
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
    );
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${_months[date.month - 1]} ${date.year}';
  }

  static String _formatRupiahShort(num value) {
    if (value >= 1000000000) {
      return 'Rp ${(value / 1000000000).toStringAsFixed(1)} M';
    }
    if (value >= 1000000) {
      return 'Rp ${(value / 1000000).toStringAsFixed(1)} Jt';
    }
    if (value >= 1000) {
      return 'Rp ${(value / 1000).toStringAsFixed(0)} Rb';
    }
    return 'Rp $value';
  }
}

/// Pemilih foto bukti transfer: pratinjau lokal + tombol hapus.
class _ProofPicker extends StatelessWidget {
  const _ProofPicker({
    required this.file,
    required this.onPick,
    required this.onRemove,
  });

  final File? file;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.lightBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: file != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(file!, fit: BoxFit.cover),
                    )
                  : const Icon(
                      Icons.photo_camera_rounded,
                      color: AppColors.emeraldPrimary,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                file == null
                    ? 'Foto Bukti Transfer (Opsional)'
                    : 'Foto siap diunggah — ketuk untuk mengganti',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            if (onRemove != null)
              IconButton(
                tooltip: 'Hapus foto',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}
