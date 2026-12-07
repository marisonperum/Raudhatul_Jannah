// ============================================================================
// FORM TAMBAH / EDIT PENGUMUMAN & UNDANGAN — Appwrite Single Source of Truth
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  late final TextEditingController _startTimeController;
  late final TextEditingController _endTimeController;
  late final TextEditingController _locationController;

  bool _isUndangan = false;
  String _targetBlok = 'Semua Blok';
  String _priority = 'Normal'; // Normal | Penting | Mendesak
  DateTime? _eventDate;
  bool _isSaving = false;

  bool get _isEdit => widget.item != null;

  static const List<String> _days = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  final List<String> _blokOptions = [
    'Semua Blok',
    'Blok A',
    'Blok B',
    'Blok C',
    'Blok D',
    'Blok E',
    'Blok F',
  ];

  final List<String> _priorityOptions = ['Normal', 'Penting', 'Mendesak'];

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _titleController = TextEditingController(text: item?.title ?? '');
    _contentController = TextEditingController(text: item?.content ?? '');
    _startTimeController = TextEditingController(text: item?.eventStartTime ?? '08:00 WIB');
    _endTimeController = TextEditingController(text: item?.eventEndTime ?? '10:30 WIB');
    _locationController = TextEditingController(
      text: item?.eventLocation ?? 'Masjid Raudhatul Jannah, Perumahan Marison, Karangduwet RT 23 RW 10, Karangrejek Wonosari',
    );

    _isUndangan = item?.isUndangan ?? false;
    _targetBlok = item?.targetBlock ?? item?.targetBlok ?? 'Semua Blok';
    _priority = item?.priorityLevel ?? item?.priority ?? 'Normal';
    _eventDate = item?.eventDate ?? (item?.isUndangan == true ? DateTime.now().add(const Duration(days: 3)) : null);

    _titleController.addListener(_updateState);
    _contentController.addListener(_updateState);
    _startTimeController.addListener(_updateState);
    _endTimeController.addListener(_updateState);
    _locationController.addListener(_updateState);
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_updateState);
    _contentController.removeListener(_updateState);
    _startTimeController.removeListener(_updateState);
    _endTimeController.removeListener(_updateState);
    _locationController.removeListener(_updateState);

    _titleController.dispose();
    _contentController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _locationController.dispose();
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

  Future<void> _pickEventDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? DateTime.now().add(const Duration(days: 3)),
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
      setState(() => _eventDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  static String _formatDayAndDate(DateTime date) {
    final dayName = _days[date.weekday - 1];
    final day = date.day.toString().padLeft(2, '0');
    return '$dayName, $day ${_months[date.month - 1]} ${date.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

    if (_isUndangan) {
      if (_eventDate == null) {
        _showSnack('Tanggal acara wajib dipilih untuk Undangan Resmi.', isError: true);
        return;
      }
      if (_startTimeController.text.trim().isEmpty) {
        _showSnack('Jam mulai acara wajib diisi untuk Undangan Resmi.', isError: true);
        return;
      }
      if (_locationController.text.trim().isEmpty) {
        _showSnack('Lokasi acara wajib diisi untuk Undangan Resmi.', isError: true);
        return;
      }
    }

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      _showSnack('Sesi berakhir, silakan masuk kembali.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      final repository = ref.read(pengumumanRepositoryProvider);
      final title = _titleController.text.trim();
      final content = _contentController.text.trim();
      final commType = _isUndangan ? 'official_invitation' : 'announcement';

      if (_isEdit) {
        await repository.updateAnnouncement(
          widget.item!.id,
          title: title,
          content: content,
          isUndangan: _isUndangan,
          targetBlok: _targetBlok,
          communicationType: commType,
          priorityLevel: _priority,
          targetBlock: _targetBlok,
          eventDate: _isUndangan ? _eventDate : null,
          eventStartTime: _isUndangan ? _startTimeController.text.trim() : '',
          eventEndTime: _isUndangan ? _endTimeController.text.trim() : '',
          eventLocation: _isUndangan ? _locationController.text.trim() : '',
          letterNumber: widget.item?.letterNumber ?? '',
        );
        _showSnack('Informasi resmi berhasil diperbarui di Appwrite.');
      } else {
        await repository.createAnnouncement(
          title: title,
          content: content,
          createdBy: user.uid,
          isUndangan: _isUndangan,
          targetBlok: _targetBlok,
          communicationType: commType,
          priorityLevel: _priority,
          targetBlock: _targetBlok,
          eventDate: _isUndangan ? _eventDate : null,
          eventStartTime: _isUndangan ? _startTimeController.text.trim() : '',
          eventEndTime: _isUndangan ? _endTimeController.text.trim() : '',
          eventLocation: _isUndangan ? _locationController.text.trim() : '',
        );
        _showSnack('Informasi resmi berhasil diterbitkan ke Appwrite.');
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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isEdit ? 'Edit Komunikasi Resmi' : 'Buat Komunikasi Resmi Majelis',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Sampaikan pengumuman atau undangan resmi secara cepat dan tepercaya',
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

            // Form Body Flow
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. JUDUL / PERIHAL (Utama)
                      _SectionContainer(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Judul / Perihal *'),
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
                                return 'Judul / perihal wajib diisi.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: _isUndangan
                                  ? 'contoh: Undangan Pengajian Akbar & Doa Bersama'
                                  : 'contoh: Pengumuman Kerja Bakti Kebersihan Masjid',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                              prefixIcon: Icon(
                                _isUndangan ? Icons.mark_email_read_rounded : Icons.campaign_rounded,
                                color: _isUndangan ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                                size: 20,
                              ),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: _isUndangan ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 2. ISI PENGUMUMAN / UNDANGAN
                      _SectionContainer(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Isi Pengumuman / Pesan Official *'),
                          TextFormField(
                            controller: _contentController,
                            maxLines: 4,
                            minLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              height: 1.45,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Isi pengumuman wajib diisi.';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Tuliskan detail poin pengumuman, perihal, atau instruksi resmi untuk jamaah...',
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

                      // 3. JENIS PUBLIKASI (Segmented Selector)
                      _SectionContainer(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Jenis Publikasi'),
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
                                      setState(() => _isUndangan = false);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: !_isUndangan ? AppColors.emeraldPrimary : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.campaign_rounded, size: 16, color: !_isUndangan ? Colors.white : AppColors.textSecondary),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Pengumuman Biasa',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: !_isUndangan ? Colors.white : AppColors.textSecondary,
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
                                      setState(() {
                                        _isUndangan = true;
                                        _eventDate ??= DateTime.now().add(const Duration(days: 3));
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _isUndangan ? AppColors.goldLuxury : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.mark_email_read_rounded, size: 16, color: _isUndangan ? Colors.white : AppColors.textSecondary),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Undangan Resmi (PDF)',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: _isUndangan ? Colors.white : AppColors.textSecondary,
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

                      // 4. FIELD MANDATORI UNDANGAN RESMI (Hanya Muncul Jika Mode Undangan Aktif)
                      if (_isUndangan) ...[
                        _SectionContainer(
                          bgColor: cardBg,
                          borderColor: AppColors.goldLuxury.withValues(alpha: 0.5),
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.event_available_rounded, size: 16, color: AppColors.goldLuxury),
                                const SizedBox(width: 8),
                                Text(
                                  'DETAIL ACARA UNDANGAN (APPWRITE DATA)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldLuxury,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Tanggal Acara
                            _ModernLabel(label: '📅 Tanggal Acara *'),
                            InkWell(
                              onTap: _pickEventDate,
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
                                    const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.goldLuxury),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _eventDate != null ? _formatDayAndDate(_eventDate!) : 'Pilih Tanggal Acara',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Jam Mulai & Jam Selesai
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _ModernLabel(label: '🕒 Jam Mulai *'),
                                      TextFormField(
                                        controller: _startTimeController,
                                        style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimary),
                                        validator: (v) {
                                          if (_isUndangan && (v == null || v.trim().isEmpty)) {
                                            return 'Jam mulai wajib diisi';
                                          }
                                          return null;
                                        },
                                        decoration: InputDecoration(
                                          hintText: '08:00 WIB',
                                          prefixIcon: const Icon(Icons.access_time_rounded, color: AppColors.goldLuxury, size: 18),
                                          filled: true,
                                          fillColor: inputBg,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _ModernLabel(label: '🕒 Jam Selesai'),
                                      TextFormField(
                                        controller: _endTimeController,
                                        style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimary),
                                        decoration: InputDecoration(
                                          hintText: '10:30 WIB',
                                          prefixIcon: const Icon(Icons.access_time_filled_rounded, color: AppColors.goldLuxury, size: 18),
                                          filled: true,
                                          fillColor: inputBg,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // Lokasi Acara
                            _ModernLabel(label: '📍 Lokasi Acara Lengkap *'),
                            TextFormField(
                              controller: _locationController,
                              maxLines: 2,
                              style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimary),
                              validator: (v) {
                                if (_isUndangan && (v == null || v.trim().isEmpty)) {
                                  return 'Lokasi acara wajib diisi';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: 'Masjid Raudhatul Jannah, Perumahan Marison, Karangduwet RT 23 RW 10, Karangrejek Wonosari',
                                prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.goldLuxury, size: 18),
                                filled: true,
                                fillColor: inputBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Target Wilayah / Blok Penerima Undangan
                            _ModernLabel(label: 'Target Wilayah / Blok Penerima Undangan'),
                            DropdownButtonFormField<String>(
                              initialValue: _targetBlok,
                              style: GoogleFonts.plusJakartaSans(
                                color: isDark ? Colors.white : AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.location_city_rounded, color: AppColors.goldLuxury, size: 18),
                                filled: true,
                                fillColor: inputBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                              ),
                              dropdownColor: cardBg,
                              items: _blokOptions.map((blok) {
                                return DropdownMenuItem<String>(
                                  value: blok,
                                  child: Text(blok),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _targetBlok = val);
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                      ],

                      // 5. PENGATURAN PRIORITAS
                      _SectionContainer(
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernLabel(label: 'Tingkat Prioritas Informasi'),
                          Row(
                            children: _priorityOptions.map((p) {
                              final isSelected = _priority == p;
                              Color chipColor = AppColors.emeraldPrimary;
                              if (p == 'Penting') chipColor = AppColors.goldLuxury;
                              if (p == 'Mendesak') chipColor = Colors.red;

                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: InkWell(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() => _priority = p);
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isSelected ? chipColor.withValues(alpha: 0.15) : inputBg,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected ? chipColor : borderColor,
                                          width: isSelected ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Text(
                                        p,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                          color: isSelected ? chipColor : AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 6. PREVIEW PUBLIKASI CARD (Reads Same Appwrite Source Data)
                      _PublicationPreviewCard(
                        title: _titleController.text.trim(),
                        content: _contentController.text.trim(),
                        isUndangan: _isUndangan,
                        targetBlok: _targetBlok,
                        priority: _priority,
                        eventDate: _eventDate,
                        eventStartTime: _startTimeController.text.trim(),
                        eventEndTime: _endTimeController.text.trim(),
                        eventLocation: _locationController.text.trim(),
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
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(
                _isSaving
                    ? 'Menerbitkan Informasi...'
                    : (_isEdit ? 'Simpan Perubahan Informasi' : 'Terbitkan Informasi Resmi'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  letterSpacing: 0.3,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isUndangan ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                foregroundColor: _isUndangan ? AppColors.textPrimary : Colors.white,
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

/// Helper Section Container
class _SectionContainer extends StatelessWidget {
  const _SectionContainer({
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

/// Live Publication Preview Card Component
class _PublicationPreviewCard extends StatelessWidget {
  const _PublicationPreviewCard({
    required this.title,
    required this.content,
    required this.isUndangan,
    required this.targetBlok,
    required this.priority,
    required this.eventDate,
    required this.eventStartTime,
    required this.eventEndTime,
    required this.eventLocation,
    required this.cardBg,
    required this.borderColor,
  });

  final String title;
  final String content;
  final bool isUndangan;
  final String targetBlok;
  final String priority;
  final DateTime? eventDate;
  final String eventStartTime;
  final String eventEndTime;
  final String eventLocation;
  final Color cardBg;
  final Color borderColor;

  static const List<String> _days = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  static const List<String> _months = [
    'Januar', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String _formatDayAndDate(DateTime date) {
    final dayName = _days[date.weekday - 1];
    final day = date.day.toString().padLeft(2, '0');
    return '$dayName, $day ${_months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayTitle = title.isEmpty ? 'Judul / Perihal Komunikasi' : title;
    final displayContent = content.isEmpty
        ? 'Ringkasan isi pengumuman atau undangan resmi akan tampil di sini di aplikasi jamaah...'
        : content;

    final displayDate = eventDate != null
        ? _formatDayAndDate(eventDate!)
        : 'Minggu, 13 Desember 2026';
    final displayTime = eventStartTime.isNotEmpty
        ? '$eventStartTime${eventEndTime.isNotEmpty ? " - $eventEndTime" : ""}'
        : '08.00 - 10.30 WIB';
    final displayLocation = eventLocation.isNotEmpty
        ? eventLocation
        : 'Masjid Raudhatul Jannah, Perumahan Marison';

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
              border: Border.all(
                color: isUndangan
                    ? AppColors.goldLuxury.withValues(alpha: 0.4)
                    : AppColors.emeraldPrimary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isUndangan
                            ? AppColors.goldLuxury.withValues(alpha: 0.18)
                            : AppColors.emeraldPrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isUndangan ? 'Undangan ($targetBlok)' : 'Pengumuman Resmi',
                        style: GoogleFonts.plusJakartaSans(
                          color: isUndangan ? const Color(0xFF92400E) : AppColors.emeraldPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (priority != 'Normal')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: priority == 'Mendesak'
                              ? Colors.red.withValues(alpha: 0.15)
                              : AppColors.goldLuxury.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          priority,
                          style: GoogleFonts.plusJakartaSans(
                            color: priority == 'Mendesak' ? Colors.red : const Color(0xFF92400E),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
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
                if (isUndangan) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.goldLuxury.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.goldLuxury),
                            const SizedBox(width: 6),
                            Text(
                              displayDate,
                              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.goldLuxury),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              displayTime,
                              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                displayLocation,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  displayContent,
                  maxLines: isUndangan ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (isUndangan) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.picture_as_pdf_rounded, size: 14, color: AppColors.emeraldPrimary),
                        const SizedBox(width: 6),
                        Text(
                          '📄 Lihat / Unduh Undangan PDF',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emeraldPrimary,
                          ),
                        ),
                      ],
                    ),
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
