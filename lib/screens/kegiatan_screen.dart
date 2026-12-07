import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/error/failure.dart';
import '../features/agenda/domain/entities/agenda_entity.dart';
import '../features/agenda/domain/entities/event_registration_entity.dart';
import '../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../features/agenda/providers/event_registration_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';

/// Premium Production-Ready Kegiatan & Pengajian Screen
class KegiatanScreen extends ConsumerStatefulWidget {
  const KegiatanScreen({super.key});

  @override
  ConsumerState<KegiatanScreen> createState() => _KegiatanScreenState();
}

class _KegiatanScreenState extends ConsumerState<KegiatanScreen> {
  static const List<String> _categoryValues = [
    'Semua',
    'kajian',
    'rapat',
    'bakti_sosial',
    'santunan',
    'qurban',
    'lainnya',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _sortBy = 'posting';
  String? _busyEventId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const List<String> _weekdayNames = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Ahad',
  ];

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${_weekdayNames[local.weekday - 1]}, ${local.day} ${_monthNames[local.month - 1]} ${local.year}';
  }

  int _compareEvents(AgendaEvent a, AgendaEvent b) {
    if (_sortBy == 'posting') {
      return b.createdAt.compareTo(a.createdAt);
    }
    final now = DateTime.now().toUtc();
    final aStart = a.startDate.toUtc();
    final bStart = b.startDate.toUtc();
    final aUp = aStart.isAfter(now);
    final bUp = bStart.isAfter(now);
    if (aUp != bUp) return aUp ? -1 : 1;
    return aUp
        ? aStart.compareTo(bStart)
        : bStart.compareTo(aStart);
  }

  String _sortLabel(String mode) =>
      mode == 'posting' ? 'Terbaru Diposting' : 'Waktu Mulai Terdekat';

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatWaktu(AgendaEvent event) {
    final start = event.startDate.toLocal();
    final end = event.endDate.toLocal();
    final sameDay =
        start.year == end.year && start.month == end.month && start.day == end.day;
    if (end.isAfter(start) && sameDay) {
      return '${_formatTime(start)} - ${_formatTime(end)} WIB';
    }
    return '${_formatTime(start)} WIB';
  }

  String _getEventStatus(AgendaEvent event) {
    if (event.status == 'cancelled') return 'Dibatalkan';
    final now = DateTime.now().toUtc();
    final start = event.startDate.toUtc();
    final end = event.endDate.toUtc();
    if (now.isAfter(start) && now.isBefore(end)) {
      return 'Sedang Berlangsung';
    } else if (now.isBefore(start)) {
      return 'Akan Datang';
    } else {
      return 'Selesai';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Sedang Berlangsung':
        return const Color(0xFF10B981);
      case 'Akan Datang':
        return AppColors.emeraldPrimary;
      case 'Selesai':
        return AppColors.textSecondary;
      case 'Dibatalkan':
        return AppColors.danger;
      default:
        return AppColors.emeraldPrimary;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'kajian':
        return AppColors.emeraldPrimary;
      case 'rapat':
        return Colors.blue.shade700;
      case 'bakti_sosial':
        return Colors.orange.shade800;
      case 'santunan':
        return Colors.purple.shade700;
      case 'qurban':
        return Colors.teal.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final kegiatanAsync = ref.watch(kegiatanListProvider);
    final allEvents = kegiatanAsync.valueOrNull ?? const <AgendaEvent>[];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;

    final filteredList = allEvents.where((event) {
      final matchesCategory =
          _selectedCategory == 'Semua' || event.category == _selectedCategory;
      final query = _searchController.text.toLowerCase();
      final matchesSearch = event.title.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList()
      ..sort(_compareEvents);

    return Scaffold(
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Column(
          children: [
            // Compressed Hero Header (Optimized Height & Density)
            Container(
              padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF021B18),
                          Color(0xFF04302A),
                          AppColors.emeraldDark,
                          AppColors.emeraldPrimary,
                        ]
                      : const [
                          Color(0xFF022B26),
                          Color(0xFF04423A),
                          AppColors.emeraldPrimary,
                          Color(0xFF0D685C),
                        ],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Sort Action Bar
                  Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        onPressed: () => smartBack(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Kegiatan & Pengajian',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          '${filteredList.length} Agenda',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.goldSoft,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Urutkan',
                        icon: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 20),
                        onSelected: (mode) => setState(() => _sortBy = mode),
                        itemBuilder: (menuContext) => [
                          for (final mode in const ['posting', 'mulai'])
                            PopupMenuItem(
                              value: mode,
                              child: Row(
                                children: [
                                  Icon(
                                    _sortBy == mode
                                        ? Icons.radio_button_checked_rounded
                                        : Icons.radio_button_off_rounded,
                                    size: 16,
                                    color: AppColors.emeraldPrimary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _sortLabel(mode),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: _sortBy == mode ? FontWeight.w700 : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Modern Compact Search Bar
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Cari kegiatan, deskripsi, atau lokasi...',
                        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 13),
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.goldLuxury, size: 18),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, color: Colors.white70, size: 16),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.black.withValues(alpha: 0.22),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Filter Chips with Fade Indicator Mask for Smooth Scrolling
                  ShaderMask(
                    shaderCallback: (Rect rect) {
                      return const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.purple, Colors.purple, Colors.transparent],
                        stops: [0.0, 0.88, 1.0],
                      ).createShader(rect);
                    },
                    blendMode: BlendMode.dstIn,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: _categoryValues.map((cat) {
                          final isSelected = _selectedCategory == cat;
                          final label = cat == 'Semua' ? cat : AgendaCategory.labelOf(cat);
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: isSelected,
                              selectedColor: AppColors.goldLuxury,
                              backgroundColor: Colors.black.withValues(alpha: 0.25),
                              labelStyle: GoogleFonts.plusJakartaSans(
                                color: isSelected ? Colors.black87 : Colors.white,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                fontSize: 11.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.goldSoft
                                      : Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              onSelected: (selected) {
                                setState(() => _selectedCategory = cat);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // List of Activities (Optimized Density for Viewport)
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: _buildBody(kegiatanAsync, allEvents, filteredList),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    invalidateEventCaches(ref);
    ref.invalidate(myEventRegistrationsProvider);
    await ref.read(kegiatanListProvider.future);
  }

  Widget _scrollableCenter(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Center(child: child),
        ),
      ),
    );
  }

  Future<void> _toggleRegistration(
    AgendaEvent event,
    EventRegistration? registration,
  ) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masuk terlebih dahulu untuk mendaftar kegiatan.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          action: SnackBarAction(
            label: 'Masuk',
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }

    setState(() => _busyEventId = event.id);
    try {
      if (registration != null) {
        await cancelEventRegistration(ref, registration.id);
      } else {
        await registerToEvent(ref, event.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            registration != null
                ? 'Pendaftaran ${event.title} dibatalkan.'
                : 'Berhasil mendaftar ke ${event.title}!',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.emeraldDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    } finally {
      if (mounted) setState(() => _busyEventId = null);
    }
  }

  Widget _buildBody(
    AsyncValue<List<AgendaEvent>> kegiatanAsync,
    List<AgendaEvent> allEvents,
    List<AgendaEvent> filteredList,
  ) {
    final myRegistrations =
        ref.watch(myEventRegistrationsProvider).valueOrNull ?? const {};
    if (kegiatanAsync.isLoading && allEvents.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (kegiatanAsync.hasError && allEvents.isEmpty) {
      final error = kegiatanAsync.error;
      final message = error is Failure
          ? error.message
          : 'Gagal memuat daftar kegiatan.';
      return _scrollableCenter(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(kegiatanListProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emeraldPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Coba Lagi',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredList.isEmpty) {
      final hasSearch = _searchController.text.isNotEmpty;
      return _scrollableCenter(
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              hasSearch
                  ? 'Kegiatan tidak ditemukan untuk pencarian ini'
                  : 'Belum ada kegiatan yang dipublikasikan',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            if (hasSearch) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                child: Text(
                  'Reset Pencarian',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final event = filteredList[index];
        final registration = myRegistrations[event.id];
        final isRegistered = registration != null;
        final isBusy = _busyEventId == event.id;
        final status = _getEventStatus(event);
        final statusColor = _getStatusColor(status);
        final categoryColor = _getCategoryColor(event.category);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Category & Status Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: categoryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          AgendaCategory.labelOf(event.category),
                          style: GoogleFonts.plusJakartaSans(
                            color: categoryColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          status,
                          style: GoogleFonts.plusJakartaSans(
                            color: statusColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Title (Visual Hierarchy #1)
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Date & Time
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.goldLuxury),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _formatDate(event.startDate),
                          style: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.access_time_rounded, size: 14, color: AppColors.goldLuxury),
                      const SizedBox(width: 6),
                      Text(
                        _formatWaktu(event),
                        style: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),

                  // Location
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),

                  // Description / Summary (Max 2 lines)
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      event.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Action Button ("Hadir / Daftar Kegiatan")
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegistered
                            ? AppColors.greenSecondary
                            : AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      onPressed: isBusy
                          ? null
                          : (status == 'Selesai' || status == 'Dibatalkan')
                              ? null
                              : () => _toggleRegistration(event, registration),
                      icon: isBusy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isRegistered ? Icons.check_circle_rounded : Icons.event_available_rounded,
                              size: 16,
                            ),
                      label: Text(
                        status == 'Selesai'
                            ? 'Kegiatan Sudah Selesai'
                            : status == 'Dibatalkan'
                                ? 'Kegiatan Dibatalkan'
                                : isRegistered
                                    ? 'Terdaftar (Ketuk untuk Batalkan)'
                                    : 'Hadir / Daftar Kegiatan',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
