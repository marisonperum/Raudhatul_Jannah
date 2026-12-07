// ============================================================================
// POLL FORM PAGE V2 — Premium Islami CRUD Form for Pengurus / Ketua / Admin
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../../theme/app_theme.dart';
import '../../domain/entities/poll_entity_v2.dart';
import '../providers/poll_providers_v2.dart';

class PollFormPageV2 extends ConsumerStatefulWidget {
  final PollEntityV2? pollToEdit;

  const PollFormPageV2({super.key, this.pollToEdit});

  @override
  ConsumerState<PollFormPageV2> createState() => _PollFormPageState();
}

class _PollFormPageState extends ConsumerState<PollFormPageV2> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isAnonymous = false;
  bool _allowMultipleChoice = false;

  final List<TextEditingController> _optionControllers = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final poll = widget.pollToEdit;
    _titleController = TextEditingController(text: poll?.title ?? '');
    _descController = TextEditingController(text: poll?.description ?? '');
    _startDate = poll?.startDate ?? DateTime.now();
    _endDate = poll?.endDate ?? DateTime.now().add(const Duration(days: 3));
    _isAnonymous = poll?.isAnonymous ?? false;
    _allowMultipleChoice = poll?.allowMultipleChoice ?? false;

    if (poll != null && poll.options.isNotEmpty) {
      for (var opt in poll.options) {
        _optionControllers.add(TextEditingController(text: opt.optionText));
      }
    } else {
      _optionControllers.add(TextEditingController(text: 'Setuju'));
      _optionControllers.add(TextEditingController(text: 'Tidak Setuju'));
    }

    _titleController.addListener(_updateState);
    _descController.addListener(_updateState);
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_updateState);
    _descController.removeListener(_updateState);
    _titleController.dispose();
    _descController.dispose();
    for (var c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOptionField() {
    HapticFeedback.lightImpact();
    setState(() {
      final controller = TextEditingController();
      controller.addListener(_updateState);
      _optionControllers.add(controller);
    });
  }

  void _removeOptionField(int index) {
    if (_optionControllers.length <= 2) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Musyawarah minimal harus memiliki 2 opsi pilihan.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFB93838),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      final c = _optionControllers.removeAt(index);
      c.removeListener(_updateState);
      c.dispose();
    });
  }

  Future<void> _selectDate(bool isStart) async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.emeraldPrimary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Harap lengkapi semua field yang wajib diisi.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFB93838),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    final filledOptions = _optionControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    if (filledOptions.length < 2) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Harap isi minimal 2 opsi pilihan musyawarah.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFB93838),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    if (filledOptions.any((option) => option.length > 500) ||
        filledOptions.join(', ').length > 5000) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Setiap opsi maksimal 500 karakter dan total opsi maksimal 5000 karakter.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFB93838),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();

    try {
      final authUser = ref.read(authStateProvider).valueOrNull;
      if (authUser == null) {
        throw StateError('Sesi pengguna tidak tersedia. Silakan masuk kembali.');
      }
      final creatorId = authUser.uid;
      final creatorName = authUser.name;
      final creatorRole = authUser.role.name;

      final nowStr = DateTime.now();
      final pollId = widget.pollToEdit?.id ?? ID.unique();
      final newPoll = PollEntityV2(
        id: pollId,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        isAnonymous: _isAnonymous,
        allowMultipleChoice: _allowMultipleChoice,
        totalVotes: widget.pollToEdit?.totalVotes ?? 0,
        createdBy: creatorId,
        createdByName: creatorName,
        creatorRole: creatorRole,
        options: [],
        userVotedOptionIds: widget.pollToEdit?.userVotedOptionIds ?? [],
        createdAt: widget.pollToEdit?.createdAt ?? nowStr,
        updatedAt: nowStr,
      );

      bool success;
      if (widget.pollToEdit != null) {
        success =
            await ref.read(pollNotifierV2Provider.notifier).updatePoll(newPoll);
      } else {
        success = await ref
            .read(pollNotifierV2Provider.notifier)
            .createPoll(newPoll, filledOptions);
      }

      setState(() => _isSubmitting = false);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.pollToEdit != null
                  ? 'Musyawarah berhasil diperbarui!'
                  : '✨ Musyawarah berhasil diterbitkan!',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: AppColors.emeraldPrimary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menerbitkan musyawarah. Periksa koneksi Anda.',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFFB93838),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Terjadi kesalahan: $e',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFFB93838),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final topPadding = MediaQuery.of(context).padding.top;

    final isEdit = widget.pollToEdit != null;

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
                          isEdit ? 'Edit Musyawarah Jamaah' : 'Buat Musyawarah Jamaah',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Sajikan pilihan terbaik untuk pengambilan keputusan bersama',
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
                      // 1. INFORMATIONAL BANNER (Ringkas & Menghemat Ruang)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldPrimary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.emeraldPrimary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome_rounded,
                                color: AppColors.goldLuxury, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Status (Akan Dimulai, Berlangsung, Selesai) diatur otomatis berdasarkan tanggal.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 2. JUDUL MUSYAWARAH
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Judul Musyawarah *'),
                          TextFormField(
                            controller: _titleController,
                            maxLength: 255,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Judul musyawarah wajib diisi';
                              }
                              if (val.trim().length < 5) {
                                return 'Judul minimal 5 karakter';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'contoh: Pemilihan Tema Kajian Ramadhan 1446 H',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                              prefixIcon: const Icon(Icons.title_rounded, color: AppColors.emeraldPrimary, size: 20),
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

                      // 3. DESKRIPSI MUSYAWARAH
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Deskripsi Musyawarah *'),
                          TextFormField(
                            controller: _descController,
                            maxLines: 3,
                            maxLength: 1000,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Deskripsi musyawarah wajib diisi';
                              }
                              if (val.trim().length < 15) {
                                return 'Deskripsi minimal 15 karakter';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Tuliskan latar belakang dan penjelasan singkat untuk pertimbangan jamaah...',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                              prefixIcon: const Icon(Icons.notes_rounded, color: AppColors.emeraldPrimary, size: 20),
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

                      // 4. OPSI PILIHAN MUSYAWARAH (Fokus Utama)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emeraldPrimary.withValues(alpha: 0.05),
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
                                    const Icon(Icons.how_to_vote_rounded, size: 18, color: AppColors.goldLuxury),
                                    const SizedBox(width: 8),
                                    Text(
                                      'OPSI PILIHAN MUSYAWARAH *',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.goldLuxury,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: _addOptionField,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldPrimary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Tambah Opsi',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ..._optionControllers.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final controller = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${idx + 1}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.emeraldPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextFormField(
                                        controller: controller,
                                        maxLength: 500,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                        validator: (v) => v == null || v.trim().isEmpty
                                            ? 'Opsi ${idx + 1} tidak boleh kosong'
                                            : null,
                                        decoration: InputDecoration(
                                          counterText: '',
                                          hintText: 'Pilihan ${idx + 1}',
                                          hintStyle: GoogleFonts.plusJakartaSans(
                                            color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                            fontSize: 12.5,
                                          ),
                                          filled: true,
                                          fillColor: inputBg,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                                        ),
                                      ),
                                    ),
                                    if (_optionControllers.length > 2) ...[
                                      const SizedBox(width: 6),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _removeOptionField(idx),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        tooltip: 'Hapus Opsi',
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 5. PENGATURAN VOTING
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.settings_suggest_rounded, size: 16, color: AppColors.goldLuxury),
                              const SizedBox(width: 8),
                              Text(
                                'PENGATURAN VOTING',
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
                          _SwitchSettingTile(
                            title: 'Polling Rahasia',
                            subtitle: 'Sembunyikan identitas pemilih dari hasil musyawarah.',
                            value: _isAnonymous,
                            icon: Icons.security_rounded,
                            bgColor: inputBg,
                            borderColor: borderColor,
                            onChanged: (val) {
                              HapticFeedback.selectionClick();
                              setState(() => _isAnonymous = val);
                            },
                          ),
                          const SizedBox(height: 8),
                          _SwitchSettingTile(
                            title: 'Multi Pilihan',
                            subtitle: 'Jamaah dapat memilih lebih dari satu opsi jawaban.',
                            value: _allowMultipleChoice,
                            icon: Icons.checklist_rounded,
                            bgColor: inputBg,
                            borderColor: borderColor,
                            onChanged: (val) {
                              HapticFeedback.selectionClick();
                              setState(() => _allowMultipleChoice = val);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 6. TANGGAL PELAKSANAAN
                      _FormSectionCard(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.goldLuxury),
                              const SizedBox(width: 8),
                              Text(
                                'TANGGAL PELAKSANAAN',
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
                                child: _DateSelectorTile(
                                  label: 'Tanggal Mulai',
                                  dateText: dateFormat.format(_startDate),
                                  icon: Icons.event_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: () => _selectDate(true),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DateSelectorTile(
                                  label: 'Tanggal Berakhir',
                                  dateText: dateFormat.format(_endDate),
                                  icon: Icons.event_available_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: () => _selectDate(false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 7. PREVIEW MUSYAWARAH (Simulasi Tampilan Sisi Jamaah)
                      _PollPreviewCard(
                        title: _titleController.text.trim(),
                        description: _descController.text.trim(),
                        options: _optionControllers.map((c) => c.text.trim()).toList(),
                        isAnonymous: _isAnonymous,
                        allowMultiple: _allowMultipleChoice,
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
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_circle_rounded, size: 20),
              label: Text(
                _isSubmitting
                    ? 'Memproses...'
                    : (isEdit ? 'Simpan Perubahan Musyawarah' : 'Terbitkan Musyawarah Jamaah'),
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
              onPressed: _isSubmitting ? null : _submitForm,
            ),
          ),
        ),
      ),
    );
  }
}

/// Helper Section Card Wrapper
class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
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

/// Switch Setting Tile Component
class _SwitchSettingTile extends StatelessWidget {
  const _SwitchSettingTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: value ? AppColors.emeraldPrimary.withValues(alpha: 0.08) : bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value ? AppColors.emeraldPrimary.withValues(alpha: 0.3) : borderColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: value ? AppColors.emeraldPrimary : AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            activeColor: AppColors.emeraldPrimary,
            activeTrackColor: AppColors.emeraldPrimary.withValues(alpha: 0.3),
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// Date Selector Tile Component
class _DateSelectorTile extends StatelessWidget {
  const _DateSelectorTile({
    required this.label,
    required this.dateText,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final String dateText;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onTap;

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
                    dateText,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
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

/// Simulated Jamaah Poll Preview Component
class _PollPreviewCard extends StatelessWidget {
  const _PollPreviewCard({
    required this.title,
    required this.description,
    required this.options,
    required this.isAnonymous,
    required this.allowMultiple,
    required this.cardBg,
    required this.borderColor,
  });

  final String title;
  final String description;
  final List<String> options;
  final bool isAnonymous;
  final bool allowMultiple;
  final Color cardBg;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayTitle = title.isEmpty ? 'Judul Musyawarah' : title;
    final displayDesc = description.isEmpty
        ? 'Deskripsi musyawarah akan tampil di sini sebagai panduan jamaah...'
        : description;

    final activeOptions = options.where((o) => o.trim().isNotEmpty).toList();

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
                'PREVIEW TAMPILAN JAMAAH',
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
                        'Musyawarah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.emeraldPrimary,
                        ),
                      ),
                    ),
                    if (isAnonymous) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Rahasia',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                    ],
                    if (allowMultiple) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Multi-Pilih',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  displayTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayDesc,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                if (activeOptions.isEmpty)
                  Text(
                    'Belum ada opsi pilihan...',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else
                  ...activeOptions.map((opt) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              allowMultiple
                                  ? Icons.check_box_outline_blank_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 16,
                              color: AppColors.emeraldPrimary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                opt,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
