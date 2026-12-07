// ============================================================================
// FORM TAMBAH / EDIT PROGRAM DONASI — Modern Fundraising Campaign Form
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
import '../domain/entities/donation_entities.dart';
import '../providers/donasi_providers.dart';

class DonationProgramFormPage extends ConsumerStatefulWidget {
  const DonationProgramFormPage({super.key, this.program});

  /// Jika tidak null, form berjalan pada mode edit.
  final DonationProgram? program;

  @override
  ConsumerState<DonationProgramFormPage> createState() =>
      _DonationProgramFormPageState();
}

class _DonationProgramFormPageState
    extends ConsumerState<DonationProgramFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _targetController;
  late final TextEditingController _bankNameController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _accountNameController;

  late DateTime _startDate;
  DateTime? _endDate;
  late String _status;
  bool _isSaving = false;
  File? _bannerFile;
  late String _existingBannerUrl;

  bool get _isEditMode => widget.program != null;

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  void initState() {
    super.initState();
    final program = widget.program;
    _titleController = TextEditingController(text: program?.title ?? '');
    _descriptionController =
        TextEditingController(text: program?.description ?? '');
    _targetController = TextEditingController(
      text: program == null
          ? ''
          : (program.targetAmount == program.targetAmount.roundToDouble()
              ? program.targetAmount.round().toString()
              : program.targetAmount.toString()),
    );
    _bankNameController = TextEditingController(text: 'BSI (Bank Syariah Indonesia)');
    _accountNumberController =
        TextEditingController(text: program?.accountNumber ?? '');
    _accountNameController =
        TextEditingController(text: program?.accountName ?? '');
    final startLocal = program?.startDate.toLocal() ??
        DateTime.now().add(const Duration(days: 1));
    _startDate = DateTime(startLocal.year, startLocal.month, startLocal.day);
    final endLocal = program?.endDate?.toLocal();
    _endDate = endLocal == null
        ? null
        : DateTime(endLocal.year, endLocal.month, endLocal.day);
    _status = program?.status ?? 'aktif';
    _existingBannerUrl = program?.bannerUrl ?? '';

    _titleController.addListener(_updateState);
    _descriptionController.addListener(_updateState);
    _targetController.addListener(_updateState);
    _accountNumberController.addListener(_updateState);
    _accountNameController.addListener(_updateState);
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_updateState);
    _descriptionController.removeListener(_updateState);
    _targetController.removeListener(_updateState);
    _accountNumberController.removeListener(_updateState);
    _accountNameController.removeListener(_updateState);

    _titleController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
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

  Future<void> _pickStartDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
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
        _startDate = DateTime(picked.year, picked.month, picked.day);
        if (_endDate != null && _endDate!.isBefore(_startDate)) {
          _endDate = null;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: _startDate,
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
        _endDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickBanner() async {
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
      setState(() => _bannerFile = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

    final target = _parseAmount(_targetController.text);
    if (target == null || target <= 0) {
      _showSnackBar('Target donasi harus angka lebih dari 0.', isError: true);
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
      if (_bannerFile != null) {
        await CloudinaryService.uploadImage(
          _bannerFile!,
          folder: '${AppConfig.cloudinaryBaseFolder}/donasi',
        );
      }

      final repository = ref.read(donationRepositoryProvider);
      if (_isEditMode) {
        await repository.updateProgram(
          widget.program!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          targetAmount: target,
          accountNumber: _accountNumberController.text.trim(),
          accountName: _accountNameController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          status: _status,
        );
      } else {
        await repository.createProgram(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          targetAmount: target,
          accountNumber: _accountNumberController.text.trim(),
          accountName: _accountNameController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          createdBy: user.uid,
          asDraft: _status == 'draft',
        );
      }

      ref.invalidate(donationProgramsProvider);

      if (!mounted) return;
      Navigator.of(context).pop();
      _showSnackBar(
        _isEditMode
            ? 'Program donasi berhasil diperbarui.'
            : 'Program donasi berhasil ditambahkan.',
        isError: false,
      );
    } catch (error) {
      _showSnackBar(
        'Gagal menyimpan program: ${AuthController.errorMessage(error)}',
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

    final parsedTarget = _parseAmount(_targetController.text) ?? 0;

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
                          _isEditMode ? 'Edit Campaign Donasi' : 'Buat Campaign Donasi Baru',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Sajikan program amal menarik untuk mengajak kebaikan jamaah',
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
                      // 1. JUDUL PROGRAM
                      _CampaignSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Judul Campaign Donasi *'),
                          TextFormField(
                            controller: _titleController,
                            textCapitalization: TextCapitalization.sentences,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Judul program wajib diisi.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'contoh: Pembangunan Menara & Renovasi Aula Majelis',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                              prefixIcon: const Icon(Icons.volunteer_activism_rounded, color: AppColors.emeraldPrimary, size: 20),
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

                      // 2. TARGET DONASI SECTION (Fokus Utama)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.goldLuxury.withValues(alpha: 0.08),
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
                                const Icon(Icons.flag_rounded, size: 16, color: AppColors.goldLuxury),
                                const SizedBox(width: 6),
                                Text(
                                  'TARGET DANA CAMPAIGN *',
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
                            TextFormField(
                              controller: _targetController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : AppColors.emeraldPrimary,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Target donasi tidak boleh kosong.';
                                }
                                final parsed = _parseAmount(value);
                                if (parsed == null || parsed <= 0) {
                                  return 'Target donasi harus angka lebih dari 0.';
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
                                      color: AppColors.goldLuxury,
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
                                  borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 2),
                                ),
                              ),
                            ),
                            if (parsedTarget > 0) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldPrimary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Target Terbilang: ${formatRupiah(parsedTarget)}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.emeraldPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 3. DESKRIPSI PROGRAM
                      _CampaignSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Deskripsi & Ajak Kebaikan *'),
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Deskripsi tidak boleh kosong.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Sampaikan latar belakang, tujuan penggunaan dana, dan ajakan sedekah untuk jamaah...',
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

                      // 4. BANNER PROGRAM DONASI
                      _BannerPickerCard(
                        file: _bannerFile,
                        existingImageUrl: _existingBannerUrl,
                        bgColor: cardBg,
                        borderColor: borderColor,
                        onPick: _pickBanner,
                        onRemove: _bannerFile == null
                            ? null
                            : () => setState(() => _bannerFile = null),
                      ),

                      const SizedBox(height: 12),

                      // 5. PERIODE PROGRAM
                      _CampaignSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.event_rounded, size: 16, color: AppColors.goldLuxury),
                              const SizedBox(width: 8),
                              Text(
                                'PERIODE CAMPAIGN',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.goldLuxury,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _DateTile(
                                  label: 'Tanggal Mulai',
                                  valueText: _formatDate(_startDate),
                                  icon: Icons.calendar_today_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: _pickStartDate,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DateTile(
                                  label: 'Tanggal Selesai',
                                  valueText: _endDate == null
                                      ? 'Berlanjut (Opsional)'
                                      : _formatDate(_endDate!),
                                  icon: Icons.event_available_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: _pickEndDate,
                                  onClear: _endDate == null
                                      ? null
                                      : () => setState(() => _endDate = null),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 6. SECTION PENERIMAAN DONASI
                      _CampaignSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.account_balance_rounded, size: 16, color: AppColors.goldLuxury),
                              const SizedBox(width: 8),
                              Text(
                                'PENERIMAAN DONASI',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.goldLuxury,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _ModernLabel(label: 'Nama Bank / Lembaga'),
                          TextFormField(
                            controller: _bankNameController,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Bank Syariah Indonesia (BSI)',
                              prefixIcon: const Icon(Icons.account_balance_outlined, color: AppColors.emeraldPrimary, size: 20),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _ModernLabel(label: 'Nomor Rekening *'),
                          TextFormField(
                            controller: _accountNumberController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nomor rekening tidak boleh kosong.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'contoh: 7123456789',
                              prefixIcon: const Icon(Icons.credit_card_rounded, color: AppColors.emeraldPrimary, size: 20),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _ModernLabel(label: 'Nama Pemilik Rekening *'),
                          TextFormField(
                            controller: _accountNameController,
                            textCapitalization: TextCapitalization.words,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama pemilik rekening tidak boleh kosong.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'contoh: Majelis Ta\'lim Raudhatul Jannah',
                              prefixIcon: const Icon(Icons.person_rounded, color: AppColors.emeraldPrimary, size: 20),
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

                      const SizedBox(height: 12),

                      // 7. STATUS PROGRAM (Segmented Control)
                      _CampaignSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Status Campaign'),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: inputBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() => _status = 'aktif');
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _status == 'aktif' ? AppColors.success : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.check_circle_rounded, size: 16, color: _status == 'aktif' ? Colors.white : AppColors.textSecondary),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Aktif',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: _status == 'aktif' ? Colors.white : AppColors.textSecondary,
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
                                      setState(() => _status = 'ditutup');
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _status == 'ditutup' ? AppColors.warning : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.pause_circle_rounded, size: 16, color: _status == 'ditutup' ? Colors.white : AppColors.textSecondary),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Ditutup / Selesai',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: _status == 'ditutup' ? Colors.white : AppColors.textSecondary,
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
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 8. PROGRAM PREVIEW CARD (Simulasi Tampilan Jamaah)
                      _CampaignPreviewCard(
                        title: _titleController.text.trim(),
                        description: _descriptionController.text.trim(),
                        targetAmount: parsedTarget,
                        accountNumber: _accountNumberController.text.trim(),
                        accountName: _accountNameController.text.trim(),
                        bannerFile: _bannerFile,
                        existingBannerUrl: _existingBannerUrl,
                        status: _status,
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
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.favorite_rounded, size: 20),
              label: Text(
                _isSaving
                    ? 'Menyimpan Campaign...'
                    : (_isEditMode ? 'Simpan Perubahan Campaign' : 'Terbitkan Campaign Donasi'),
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

/// Helper Section Card Wrapper
class _CampaignSectionCard extends StatelessWidget {
  const _CampaignSectionCard({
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

/// Date Selector Component
class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.valueText,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String valueText;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ModernLabel(label: label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: AppColors.emeraldPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    valueText,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (onClear != null)
                  GestureDetector(
                    onTap: onClear,
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Banner Upload Card Component
class _BannerPickerCard extends StatelessWidget {
  const _BannerPickerCard({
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
    final hasBanner = file != null || existingImageUrl.isNotEmpty;

    Widget? preview;
    if (file != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(file!, fit: BoxFit.cover, width: double.infinity, height: 110),
      );
    } else if (existingImageUrl.isNotEmpty) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          existingImageUrl.startsWith('http')
              ? existingImageUrl
              : CloudinaryService.optimizedUrl(existingImageUrl, width: 600),
          fit: BoxFit.cover,
          width: double.infinity,
          height: 110,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, color: AppColors.textSecondary),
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
          _ModernLabel(label: 'Banner Campaign Donasi (Foto Utama)'),
          InkWell(
            onTap: onPick,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: hasBanner
                    ? AppColors.emeraldPrimary.withValues(alpha: 0.08)
                    : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hasBanner
                      ? AppColors.emeraldPrimary.withValues(alpha: 0.3)
                      : borderColor,
                ),
              ),
              child: Column(
                children: [
                  if (preview != null) ...[
                    preview,
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.edit_rounded, size: 16, color: AppColors.emeraldPrimary),
                        const SizedBox(width: 6),
                        Text('Ketuk untuk mengganti banner', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.emeraldPrimary, fontWeight: FontWeight.w700)),
                        if (onRemove != null) ...[
                          const SizedBox(width: 12),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                            onPressed: onRemove,
                          ),
                        ],
                      ],
                    ),
                  ] else ...[
                    Container(
                      height: 80,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_photo_alternate_rounded, color: AppColors.emeraldPrimary, size: 32),
                          const SizedBox(height: 6),
                          Text(
                            'Tambahkan Banner Gambar Campaign',
                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.emeraldPrimary),
                          ),
                          Text(
                            'Ambil foto dari Kamera atau Galeri untuk menarik simpati jamaah',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live Jamaah Campaign Preview Card Component
class _CampaignPreviewCard extends StatelessWidget {
  const _CampaignPreviewCard({
    required this.title,
    required this.description,
    required this.targetAmount,
    required this.accountNumber,
    required this.accountName,
    required this.bannerFile,
    required this.existingBannerUrl,
    required this.status,
    required this.cardBg,
    required this.borderColor,
  });

  final String title;
  final String description;
  final double targetAmount;
  final String accountNumber;
  final String accountName;
  final File? bannerFile;
  final String existingBannerUrl;
  final String status;
  final Color cardBg;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayTitle = title.isEmpty ? 'Judul Campaign Donasi' : title;
    final displayDesc = description.isEmpty
        ? 'Deskripsi campaign akan muncul di sini sebagai penyampai amanah dan ajakan amal...'
        : description;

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
                'PREVIEW TAMPILAN CAMPAIGN JAMAAH',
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Donasi Majelis',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.emeraldPrimary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Target: ${formatRupiah(targetAmount)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLuxury,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  displayTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayDesc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 0.0,
                    minHeight: 8,
                    backgroundColor: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                    color: AppColors.emeraldPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Terkumpul: Rp 0',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.emeraldPrimary,
                      ),
                    ),
                    Text(
                      '0 %',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldLuxury,
                      ),
                    ),
                  ],
                ),
                if (accountNumber.isNotEmpty) ...[
                  const Divider(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.account_balance_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'BSI: $accountNumber a.n $accountName',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
