// ============================================================================
// FORM TAMBAH / EDIT AGENDA — Modern Productivity Form Experience
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../auth/providers/auth_providers.dart';
import '../domain/entities/agenda_entity.dart';
import '../providers/agenda_providers.dart';
import '../providers/kegiatan_kajian_providers.dart';

class AgendaFormPage extends ConsumerStatefulWidget {
  const AgendaFormPage({super.key, this.event});

  /// Jika tidak null, form berjalan pada mode edit.
  final AgendaEvent? event;

  @override
  ConsumerState<AgendaFormPage> createState() => _AgendaFormPageState();
}

class _AgendaFormPageState extends ConsumerState<AgendaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late String _category;
  late DateTime _startDate;
  late TimeOfDay _startTime;
  late DateTime _endDate;
  late TimeOfDay _endTime;
  late bool _isDraft;

  bool _isSaving = false;

  bool get _isEditMode => widget.event != null;

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    final startLocal = event?.startDate.toLocal() ??
        DateTime.now().add(const Duration(days: 1));
    final endLocal = event?.endDate.toLocal() ??
        DateTime.now().add(const Duration(days: 1, hours: 2));

    _titleController = TextEditingController(text: event?.title ?? '');
    _descriptionController =
        TextEditingController(text: event?.description ?? '');
    _locationController = TextEditingController(text: event?.location ?? '');
    _category = event?.category ?? AgendaCategory.values.first;
    _startDate = DateTime(startLocal.year, startLocal.month, startLocal.day);
    _startTime = TimeOfDay(hour: startLocal.hour, minute: startLocal.minute);
    _endDate = DateTime(endLocal.year, endLocal.month, endLocal.day);
    _endTime = TimeOfDay(hour: endLocal.hour, minute: endLocal.minute);
    _isDraft = event != null ? !event.isPublished : false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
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
        backgroundColor: isError ? const Color(0xFFB93838) : AppColors.emeraldPrimary,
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
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _pickStartTime() async {
    HapticFeedback.lightImpact();
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (dialogContext, child) => Theme(
        data: Theme.of(dialogContext).copyWith(
          colorScheme: Theme.of(dialogContext)
              .colorScheme
              .copyWith(primary: AppColors.emeraldPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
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
    if (picked != null) setState(() => _endDate = picked);
  }

  Future<void> _pickEndTime() async {
    HapticFeedback.lightImpact();
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      builder: (dialogContext, child) => Theme(
        data: Theme.of(dialogContext).copyWith(
          colorScheme: Theme.of(dialogContext)
              .colorScheme
              .copyWith(primary: AppColors.emeraldPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _endTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

    final start = DateTime(
      _startDate.year,
      _startDate.month,
      _startDate.day,
      _startTime.hour,
      _startTime.minute,
    );
    final end = DateTime(
      _endDate.year,
      _endDate.month,
      _endDate.day,
      _endTime.hour,
      _endTime.minute,
    );

    if (!end.isAfter(start)) {
      _showSnackBar('Waktu selesai harus setelah waktu mulai.', isError: true);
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
      final repository = ref.read(agendaRepositoryProvider);
      if (_isEditMode) {
        await repository.updateEvent(
          widget.event!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          location: _locationController.text.trim(),
          startDate: start,
          endDate: end,
          status: _isDraft ? 'draft' : 'published',
        );
      } else {
        await repository.createEvent(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          location: _locationController.text.trim(),
          startDate: start,
          endDate: end,
          createdBy: user.uid,
          asDraft: _isDraft,
        );
      }

      ref.invalidate(agendaListProvider);
      invalidateEventCaches(ref);

      if (!mounted) return;
      Navigator.of(context).pop();
      _showSnackBar(
        _isEditMode ? 'Agenda berhasil diperbarui.' : 'Agenda berhasil ditambahkan.',
        isError: false,
      );
    } catch (error) {
      _showSnackBar(
        'Gagal menyimpan agenda: ${AuthController.errorMessage(error)}',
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
              padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 20),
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
                          _isEditMode ? 'Edit Agenda Majelis' : 'Tambah Agenda Majelis',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Isi detail agenda majelis ta\'lim secara lengkap',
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SECTION 1: INFORMASI AGENDA
                      _SectionCard(
                        title: 'INFORMASI AGENDA',
                        icon: Icons.assignment_rounded,
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          _ModernTextField(
                            controller: _titleController,
                            label: 'Judul Agenda',
                            placeholder: 'contoh: Kajian Bulanan & Santunan Anak Yatim',
                            icon: Icons.title_rounded,
                            bgColor: inputBg,
                            borderColor: borderColor,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Judul agenda wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _ModernTextField(
                            controller: _descriptionController,
                            label: 'Deskripsi Kegiatan',
                            placeholder: 'Tuliskan susunan acara, pemateri, atau instruksi jamaah...',
                            icon: Icons.notes_rounded,
                            maxLines: 3,
                            bgColor: inputBg,
                            borderColor: borderColor,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Deskripsi wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _ModernTextField(
                            controller: _locationController,
                            label: 'Lokasi',
                            placeholder: 'contoh: Masjid Raudhatul Jannah / Aula Utama',
                            icon: Icons.location_on_outlined,
                            bgColor: inputBg,
                            borderColor: borderColor,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Lokasi wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 2, bottom: 6),
                                child: Text(
                                  'Kategori',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              DropdownButtonFormField<String>(
                                initialValue: _category,
                                style: GoogleFonts.plusJakartaSans(
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.category_rounded, color: AppColors.emeraldPrimary, size: 20),
                                  filled: true,
                                  fillColor: inputBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                                ),
                                dropdownColor: cardBg,
                                items: AgendaCategory.values.map((val) {
                                  return DropdownMenuItem<String>(
                                    value: val,
                                    child: Text(AgendaCategory.labelOf(val)),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _category = val);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // SECTION 2: WAKTU PELAKSANAAN
                      _SectionCard(
                        title: 'WAKTU PELAKSANAAN',
                        icon: Icons.access_time_filled_rounded,
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _DateTimeTile(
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
                                child: _DateTimeTile(
                                  label: 'Jam Mulai',
                                  valueText: _startTime.format(context),
                                  icon: Icons.access_time_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: _pickStartTime,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _DateTimeTile(
                                  label: 'Tanggal Selesai',
                                  valueText: _formatDate(_endDate),
                                  icon: Icons.event_available_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: _pickEndDate,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DateTimeTile(
                                  label: 'Jam Selesai',
                                  valueText: _endTime.format(context),
                                  icon: Icons.access_time_filled_rounded,
                                  bgColor: inputBg,
                                  borderColor: borderColor,
                                  onTap: _pickEndTime,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // SECTION 3: PUBLISHING
                      _SectionCard(
                        title: 'PUBLISHING',
                        icon: Icons.public_rounded,
                        bgColor: cardBg,
                        borderColor: borderColor,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: _isDraft
                                  ? AppColors.emeraldPrimary.withValues(alpha: 0.08)
                                  : inputBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _isDraft
                                    ? AppColors.emeraldPrimary.withValues(alpha: 0.3)
                                    : borderColor,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _isDraft
                                        ? AppColors.emeraldPrimary.withValues(alpha: 0.15)
                                        : Colors.grey.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _isDraft ? Icons.lock_clock_rounded : Icons.public_rounded,
                                    color: _isDraft ? AppColors.emeraldPrimary : AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Draft Internal Pengurus',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Agenda tidak akan tampil kepada jamaah sampai dipublikasikan.',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  activeColor: AppColors.emeraldPrimary,
                                  activeTrackColor: AppColors.emeraldPrimary.withValues(alpha: 0.3),
                                  value: _isDraft,
                                  onChanged: (val) {
                                    HapticFeedback.selectionClick();
                                    setState(() => _isDraft = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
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
                    ? 'Menyimpan...'
                    : (_isEditMode ? 'Simpan Perubahan Agenda' : 'Simpan Agenda'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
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

/// Section Container Layout
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
    required this.bgColor,
    required this.borderColor,
  });

  final String title;
  final IconData icon;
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
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.goldLuxury),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.goldLuxury,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// Custom Modern Text Field Widget
class _ModernTextField extends StatefulWidget {
  const _ModernTextField({
    required this.controller,
    required this.label,
    required this.placeholder,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String placeholder;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  State<_ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<_ModernTextField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            widget.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isFocused ? AppColors.emeraldPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            maxLines: widget.maxLines,
            textCapitalization: TextCapitalization.sentences,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: widget.placeholder,
              hintStyle: GoogleFonts.plusJakartaSans(
                color: isDark ? Colors.white38 : AppColors.textSecondary.withValues(alpha: 0.6),
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(
                widget.icon,
                color: isFocused ? AppColors.emeraldPrimary : AppColors.textSecondary,
                size: 20,
              ),
              filled: true,
              fillColor: isFocused
                  ? (isDark ? const Color(0xFF1E293B) : Colors.white)
                  : widget.bgColor,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.8),
              ),
            ),
            validator: widget.validator,
          ),
        ),
      ],
    );
  }
}

/// Compact Date / Time Selector Tile
class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.label,
    required this.valueText,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final String valueText;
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
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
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
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 16, color: AppColors.emeraldPrimary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    valueText,
                    overflow: TextOverflow.ellipsis,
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
      ],
    );
  }
}
