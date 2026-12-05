import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../features/agenda/domain/entities/agenda_entity.dart';
import '../features/agenda/pages/agenda_form_page.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../features/auth/providers/auth_providers.dart';

class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static IconData _iconForCategory(String category) {
    switch (category) {
      case 'kajian':
        return Icons.menu_book_rounded;
      case 'rapat':
        return Icons.groups_rounded;
      case 'bakti_sosial':
        return Icons.medical_services_rounded;
      case 'santunan':
        return Icons.volunteer_activism_rounded;
      case 'qurban':
        return Icons.pets_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  String _formatDate(DateTime utcDate) {
    final d = utcDate.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${_months[d.month - 1]} ${d.year}';
  }

  String _formatTime(DateTime utcDate) {
    final d = utcDate.toLocal();
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$hour:$minute WIB';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(AgendaEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Agenda?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Agenda "${event.title}" akan dihapus permanen. Lanjutkan?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Batal', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Hapus',
              style: GoogleFonts.inter(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    try {
      await ref.read(agendaRepositoryProvider).deleteEvent(event.id);
      invalidateEventCaches(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Agenda berhasil dihapus.', style: GoogleFonts.inter()),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus agenda. Coba lagi.',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final selectedCategory = ref.watch(agendaCategoryFilterProvider);
    final agendaAsync = ref.watch(agendaListProvider);

    final categories = <String>['Semua', ...AgendaCategory.values];

    final canManage = canManageContent(user);
    final canDelete = canDeleteContent(user);

    return Scaffold(
      body: Column(
        children: [
          // Seamless Emerald-Gold Gradient Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.emeraldDark,
                  AppColors.emeraldPrimary,
                  AppColors.greenSecondary,
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => smartBack(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Agenda Kalender Majelis',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        '${agendaAsync.valueOrNull?.length ?? 0} Agenda',
                        style: GoogleFonts.inter(
                          color: AppColors.goldSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (canManage)
                      IconButton(
                        tooltip: 'Tambah Agenda',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const AgendaFormPage()),
                          );
                        },
                        icon: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 26),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Cari agenda majelis atau tanggal...',
                    hintStyle: GoogleFonts.inter(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.goldLuxury),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.goldLuxury),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = selectedCategory == cat;
                      final label =
                          cat == 'Semua' ? 'Semua' : AgendaCategory.labelOf(cat);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.goldLuxury,
                          backgroundColor: Colors.black.withValues(alpha: 0.25),
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.black87 : Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected ? AppColors.goldLuxury : Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          onSelected: (selected) {
                            ref.read(agendaCategoryFilterProvider.notifier).state = cat;
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List of Agenda (dari Appwrite)
          Expanded(
            child: agendaAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded,
                          size: 56, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat agenda',
                        style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Periksa koneksi internet Anda lalu coba lagi.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          'Coba Lagi',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emeraldPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => ref.invalidate(agendaListProvider),
                      ),
                    ],
                  ),
                ),
              ),
              data: (agendaList) {
                final query = _searchController.text.toLowerCase();
                final filteredList = agendaList.where((event) {
                  final matchesSearch = event.title.toLowerCase().contains(query) ||
                      event.location.toLowerCase().contains(query) ||
                      _formatDate(event.startDate).toLowerCase().contains(query);
                  return matchesSearch;
                }).toList();

                if (filteredList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calendar_month_outlined,
                            size: 56, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada agenda ditemukan',
                          style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(agendaListProvider),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(
                        left: 20, right: 20, top: 8, bottom: 88),
                    itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final a = filteredList[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.goldLuxury.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  _iconForCategory(a.category),
                                  color: AppColors.goldLuxury,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.emeraldPrimary
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            AgendaCategory.labelOf(a.category),
                                            style: GoogleFonts.inter(
                                              color: AppColors.emeraldPrimary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        if (!a.isPublished) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppColors.warning
                                                  .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              'Draft',
                                              style: GoogleFonts.inter(
                                                color: AppColors.warning,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        Text(
                                          _formatDate(a.startDate),
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.goldLuxury,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      a.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded,
                                            size: 14, color: AppColors.textSecondary),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Pukul ${_formatTime(a.startDate)}',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (a.location.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on_outlined,
                                              size: 14, color: AppColors.textSecondary),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              a.location,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.inter(
                                                fontSize: 13,
                                                color: AppColors.textSecondary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              // Menu Edit / Hapus
                              if (canManage || canDelete)
                                PopupMenuButton<String>(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  icon: const Icon(Icons.more_vert_rounded,
                                      color: AppColors.textSecondary),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AgendaFormPage(event: a),
                                        ),
                                      );
                                    } else if (value == 'delete') {
                                      _confirmDelete(a);
                                    }
                                  },
                                  itemBuilder: (menuContext) => [
                                    if (canManage)
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            const Icon(Icons.edit_rounded,
                                                size: 18,
                                                color: AppColors.emeraldPrimary),
                                            const SizedBox(width: 10),
                                            Text('Edit',
                                                style: GoogleFonts.inter()),
                                          ],
                                        ),
                                      ),
                                    if (canDelete)
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            const Icon(Icons.delete_outline_rounded,
                                                size: 18, color: AppColors.danger),
                                            const SizedBox(width: 10),
                                            Text('Hapus',
                                                style: GoogleFonts.inter(
                                                    color: AppColors.danger)),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
