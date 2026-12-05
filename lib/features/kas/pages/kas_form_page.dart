// ============================================================================
// FORM TAMBAH / EDIT TRANSAKSI KAS — Appwrite `cash_transactions`.
// Mendukung unggahan foto bukti (kamera/galeri) via Cloudinary.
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
import '../domain/entities/cash_entity.dart';
import '../providers/kas_providers.dart';

class KasFormPage extends ConsumerStatefulWidget {
  const KasFormPage({super.key, this.transaction});

  /// Jika tidak null, form berjalan pada mode edit.
  final CashTransaction? transaction;

  @override
  ConsumerState<KasFormPage> createState() => _KasFormPageState();
}

class _KasFormPageState extends ConsumerState<KasFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;

  late String _transactionType;
  late DateTime _transactionDate;
  bool _isSaving = false;
  File? _proofFile;
  late String _existingProofImage;

  bool get _isEditMode => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final trx = widget.transaction;
    _descriptionController =
        TextEditingController(text: trx?.description ?? '');
    _amountController = TextEditingController(
      text: trx == null ? '' : _formatAmountForInput(trx.amount),
    );
    _transactionType = trx?.transactionType ?? 'pemasukan';
    final dateLocal = trx?.transactionDate.toLocal() ?? DateTime.now();
    _transactionDate =
        DateTime(dateLocal.year, dateLocal.month, dateLocal.day);
    _existingProofImage = trx?.proofImage ?? '';
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// Normalisasi input angka: terima "1.500.000" atau "1500000,5".
  static double? _parseAmount(String raw) {
    final normalized = raw.trim().replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  static String _formatAmountForInput(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.round().toString();
    }
    return amount.toString();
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
      initialDate: _transactionDate,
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
        _transactionDate =
            DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  /// Pilih foto bukti: kamera atau galeri.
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
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.emeraldPrimary,
              ),
              title: const Text('Galeri'),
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
      _showSnackBar('Nominal harus berupa angka lebih dari 0.', isError: true);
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
          folder: '${AppConfig.cloudinaryBaseFolder}/kas',
        );
      }

      final repository = ref.read(cashRepositoryProvider);
      if (_isEditMode) {
        await repository.updateTransaction(
          widget.transaction!.id,
          transactionType: _transactionType,
          description: _descriptionController.text.trim(),
          amount: amount,
          transactionDate: _transactionDate,
        );
      } else {
        await repository.createTransaction(
          transactionType: _transactionType,
          description: _descriptionController.text.trim(),
          amount: amount,
          transactionDate: _transactionDate,
          createdBy: user.name,
          creatorTeams: creatorTeamsFor(user),
          proofImage: proofImage ?? '',
        );
      }

      ref.invalidate(cashListProvider);
      ref.invalidate(cashSummaryProvider);

      if (!mounted) return;
      Navigator.of(context).pop();
      _showSnackBar(
        _isEditMode
            ? 'Transaksi kas berhasil diperbarui.'
            : 'Transaksi kas berhasil ditambahkan.',
        isError: false,
      );
    } catch (error) {
      _showSnackBar(
        'Gagal menyimpan transaksi: ${AuthController.errorMessage(error)}',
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
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: AppColors.emeraldPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEditMode ? 'Edit Transaksi Kas' : 'Tambah Transaksi Kas',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail Transaksi',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _transactionType,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      'Jenis Transaksi',
                      Icons.swap_vert_rounded,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'pemasukan',
                        child: Text(CashTransaction.labelPemasukan),
                      ),
                      DropdownMenuItem(
                        value: 'pengeluaran',
                        child: Text(CashTransaction.labelPengeluaran),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _transactionType = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    style: GoogleFonts.inter(),
                    decoration: _inputDecoration(
                      'Keterangan',
                      Icons.notes_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Keterangan tidak boleh kosong.';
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
                      'Nominal (Rp)',
                      Icons.payments_rounded,
                    ).copyWith(hintText: 'Contoh: 250000'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nominal tidak boleh kosong.';
                      }
                      final parsed = _parseAmount(value);
                      if (parsed == null || parsed <= 0) {
                        return 'Nominal harus berupa angka lebih dari 0.';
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
                        'Tanggal Transaksi',
                        Icons.calendar_today_rounded,
                      ),
                      child: Text(
                        _formatDate(_transactionDate),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _KasProofPicker(
                    file: _proofFile,
                    existingImageUrl: _existingProofImage,
                    onPick: _pickProof,
                    onRemove: _proofFile == null
                        ? null
                        : () => setState(() => _proofFile = null),
                  ),
                  const SizedBox(height: 24),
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
                          : const Icon(Icons.save_rounded),
                      label: Text(
                        _isSaving
                            ? 'Menyimpan...'
                            : (_isEditMode
                                ? 'Simpan Perubahan'
                                : 'Simpan Transaksi'),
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
      ),
    );
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${_months[date.month - 1]} ${date.year}';
  }
}

/// Pemilih foto bukti transaksi (kamera/galeri): pratinjau + tombol hapus.
/// Pada mode edit, foto lama tetap tampil bila tidak diganti.
class _KasProofPicker extends StatelessWidget {
  const _KasProofPicker({
    required this.file,
    required this.existingImageUrl,
    required this.onPick,
    required this.onRemove,
  });

  final File? file;
  final String existingImageUrl;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    Widget? preview;
    if (file != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(file!, fit: BoxFit.cover, width: 56, height: 56),
      );
    } else if (existingImageUrl.isNotEmpty) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          existingImageUrl.startsWith('http')
              ? existingImageUrl
              : CloudinaryService.optimizedUrl(existingImageUrl, width: 200),
          fit: BoxFit.cover,
          width: 56,
          height: 56,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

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
              child: preview ??
                  const Icon(
                    Icons.add_a_photo_rounded,
                    color: AppColors.emeraldPrimary,
                  ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                file == null && existingImageUrl.isEmpty
                    ? 'Foto Bukti (Opsional) — Kamera / Galeri'
                    : 'Foto siap — ketuk untuk mengganti',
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
