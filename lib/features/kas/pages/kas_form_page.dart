// ============================================================================
// FORM TAMBAH / EDIT TRANSAKSI KAS — Modern Fast Financial Form Experience
// ============================================================================
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_config.dart';
import '../../../features/beranda/providers/beranda_providers.dart' show formatRupiah;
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

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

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
    _transactionDate = DateTime(dateLocal.year, dateLocal.month, dateLocal.day);
    _existingProofImage = trx?.proofImage ?? '';

    _amountController.addListener(_onAmountChanged);
  }

  void _onAmountChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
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

  Future<void> _pickDate() async {
    HapticFeedback.lightImpact();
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
        _transactionDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  /// Pilih foto bukti: kamera atau galeri.
  Future<void> _pickProof() async {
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
              title: Text('Kamera', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.emeraldPrimary,
              ),
              title: Text('Galeri Foto', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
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
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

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
    HapticFeedback.mediumImpact();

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

    final isIncome = _transactionType == 'pemasukan';
    final parsedAmount = _parseAmount(_amountController.text) ?? 0;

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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isEditMode ? 'Edit Transaksi Kas' : 'Pencatatan Kas Majelis',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Catat pemasukan atau pengeluaran secara cepat dan transparan',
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
                      // 1. PROMINENT TRANSACTION TYPE (Segmented Control)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _transactionType = 'pemasukan');
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isIncome ? AppColors.success : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: isIncome
                                        ? [
                                            BoxShadow(
                                              color: AppColors.success.withValues(alpha: 0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_downward_rounded,
                                        size: 18,
                                        color: isIncome ? Colors.white : AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Pemasukan Kas',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: isIncome ? Colors.white : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _transactionType = 'pengeluaran');
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: !isIncome ? AppColors.warning : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: !isIncome
                                        ? [
                                            BoxShadow(
                                              color: AppColors.warning.withValues(alpha: 0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 18,
                                        color: !isIncome ? Colors.white : AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Pengeluaran Kas',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: !isIncome ? Colors.white : AppColors.textSecondary,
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

                      const SizedBox(height: 14),

                      // 2. NOMINAL PRIORITY CARD (Fokus Utama)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isIncome
                                ? AppColors.success.withValues(alpha: 0.4)
                                : AppColors.warning.withValues(alpha: 0.4),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (isIncome ? AppColors.success : AppColors.warning)
                                  .withValues(alpha: 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.payments_rounded,
                                  size: 16,
                                  color: isIncome ? AppColors.success : AppColors.warning,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'NOMINAL TRANSAKSI *',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isIncome ? AppColors.success : AppColors.warning,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: isIncome ? AppColors.success : AppColors.warning,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nominal transaksi wajib diisi.';
                                }
                                final parsed = _parseAmount(value);
                                if (parsed == null || parsed <= 0) {
                                  return 'Nominal harus berupa angka lebih dari 0.';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(left: 14, right: 10),
                                  child: Text(
                                    'Rp',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: isIncome ? AppColors.success : AppColors.warning,
                                    ),
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                                hintText: '0',
                                hintStyle: GoogleFonts.poppins(
                                  color: isDark ? Colors.white24 : Colors.grey.shade400,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                                filled: true,
                                fillColor: inputBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderColor)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: isIncome ? AppColors.success : AppColors.warning,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            if (parsedAmount > 0) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (isIncome ? AppColors.success : AppColors.warning)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Terbilang: ${formatRupiah(parsedAmount)}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isIncome ? AppColors.success : AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 3. KETERANGAN TRANSAKSI & TANGGAL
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
                            Padding(
                              padding: const EdgeInsets.only(left: 2, bottom: 6),
                              child: Text(
                                'Keterangan Transaksi *',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 2,
                              textCapitalization: TextCapitalization.sentences,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Keterangan tidak boleh kosong.';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: isIncome
                                    ? 'contoh: Infaq Pengajian Rutin Malam Jumat'
                                    : 'contoh: Pembelian Karpet & Sound System Majelis',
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

                            const SizedBox(height: 12),

                            Padding(
                              padding: const EdgeInsets.only(left: 2, bottom: 6),
                              child: Text(
                                'Tanggal Transaksi',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                decoration: BoxDecoration(
                                  color: inputBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.emeraldPrimary),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _formatDate(_transactionDate),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. INTERACTIVE PHOTO UPLOAD CARD
                      _KasProofPicker(
                        file: _proofFile,
                        existingImageUrl: _existingProofImage,
                        bgColor: cardBg,
                        borderColor: borderColor,
                        onPick: _pickProof,
                        onRemove: _proofFile == null
                            ? null
                            : () => setState(() => _proofFile = null),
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
                  : const Icon(Icons.check_circle_rounded, size: 20),
              label: Text(
                _isSaving
                    ? 'Menyimpan Transaksi...'
                    : (_isEditMode ? 'Simpan Perubahan Kas' : 'Simpan Transaksi Kas'),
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

/// Pemilih foto bukti transaksi (kamera/galeri): pratinjau + tombol hapus.
class _KasProofPicker extends StatelessWidget {
  const _KasProofPicker({
    required this.file,
    required this.existingImageUrl,
    required this.bgColor,
    required this.borderColor,
    required this.onPick,
    required this.onRemove,
  });

  final File? file;
  final String existingImageUrl;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPhoto = file != null || existingImageUrl.isNotEmpty;

    Widget? preview;
    if (file != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(file!, fit: BoxFit.cover, width: 64, height: 64),
      );
    } else if (existingImageUrl.isNotEmpty) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          existingImageUrl.startsWith('http')
              ? existingImageUrl
              : CloudinaryService.optimizedUrl(existingImageUrl, width: 200),
          fit: BoxFit.cover,
          width: 64,
          height: 64,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded, size: 16, color: AppColors.goldLuxury),
                const SizedBox(width: 6),
                Text(
                  'FOTO BUKTI TRANSAKSI (OPSIONAL)',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldLuxury,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onPick,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: hasPhoto
                    ? AppColors.emeraldPrimary.withValues(alpha: 0.08)
                    : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hasPhoto
                      ? AppColors.emeraldPrimary.withValues(alpha: 0.3)
                      : borderColor,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: preview ??
                        const Icon(
                          Icons.add_a_photo_rounded,
                          color: AppColors.emeraldPrimary,
                          size: 26,
                        ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasPhoto ? 'Foto Bukti Siap' : 'Tambahkan Foto Bukti',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasPhoto
                              ? 'Ketuk untuk mengganti foto struk/nota.'
                              : 'Ambil foto nota/struk atau pilih dari galeri.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onRemove != null)
                    IconButton(
                      tooltip: 'Hapus foto',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                        size: 22,
                      ),
                      onPressed: onRemove,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
