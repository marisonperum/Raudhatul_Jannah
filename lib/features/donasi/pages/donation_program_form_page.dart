// ============================================================================
// FORM TAMBAH / EDIT PROGRAM DONASI — Appwrite `donation_programs`
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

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
  late final TextEditingController _accountNumberController;
  late final TextEditingController _accountNameController;

  late DateTime _startDate;
  DateTime? _endDate;
  late String _status;
  bool _isSaving = false;

  bool get _isEditMode => widget.program != null;

  static const List<String> _statusCreate = ['aktif', 'draft'];
  static const List<String> _statusEdit = [
    'aktif',
    'draft',
    'selesai',
    'ditutup',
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
    _accountNumberController =
        TextEditingController(text: program?.accountNumber ?? '');
    _accountNameController =
        TextEditingController(text: program?.accountName ?? '');
    final startLocal = program?.startDate.toLocal() ??
        DateTime.now().add(const Duration(days: 1));
    _startDate =
        DateTime(startLocal.year, startLocal.month, startLocal.day);
    final endLocal = program?.endDate?.toLocal();
    _endDate = endLocal == null
        ? null
        : DateTime(endLocal.year, endLocal.month, endLocal.day);
    _status = program?.status ?? 'aktif';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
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
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  Future<void> _pickStartDate() async {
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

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

    try {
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
    final statusOptions = _isEditMode ? _statusEdit : _statusCreate;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: AppColors.emeraldPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEditMode ? 'Edit Program Donasi' : 'Tambah Program Donasi',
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
                    'Informasi Program',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    style: GoogleFonts.inter(),
                    decoration:
                        _inputDecoration('Judul Program', Icons.title_rounded),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Judul program tidak boleh kosong.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    style: GoogleFonts.inter(),
                    decoration: _inputDecoration(
                      'Deskripsi Program',
                      Icons.notes_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Deskripsi tidak boleh kosong.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _targetController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: GoogleFonts.inter(),
                    decoration: _inputDecoration(
                      'Target Donasi (Rp)',
                      Icons.flag_rounded,
                    ).copyWith(hintText: 'Contoh: 150000000'),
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
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      'Status Program',
                      Icons.published_with_changes_rounded,
                    ),
                    items: statusOptions
                        .map(
                          (value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(DonationProgram.labelOfStatus(value)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _status = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Rekening Tujuan',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _accountNumberController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.inter(),
                    decoration: _inputDecoration(
                      'Nomor Rekening',
                      Icons.account_balance_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nomor rekening tidak boleh kosong.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _accountNameController,
                    textCapitalization: TextCapitalization.words,
                    style: GoogleFonts.inter(),
                    decoration: _inputDecoration(
                      'Nama Pemilik Rekening',
                      Icons.person_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama pemilik rekening tidak boleh kosong.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Periode Program',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _DateTile(
                          label: 'Tanggal Mulai',
                          valueText: _formatDate(_startDate),
                          icon: Icons.calendar_today_rounded,
                          onTap: _pickStartDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DateTile(
                          label: 'Tanggal Selesai',
                          valueText: _endDate == null
                              ? 'Opsional'
                              : _formatDate(_endDate!),
                          icon: Icons.event_available_rounded,
                          onTap: _pickEndDate,
                          onClear: _endDate == null
                              ? null
                              : () => setState(() => _endDate = null),
                        ),
                      ),
                    ],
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
                                : 'Simpan Program'),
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

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.valueText,
    required this.icon,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String valueText;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.lightBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(icon, size: 16, color: AppColors.emeraldPrimary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    valueText,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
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
          ],
        ),
      ),
    );
  }
}
