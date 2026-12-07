import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../features/agenda/domain/entities/agenda_entity.dart';
import '../features/agenda/pages/agenda_form_page.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../features/auth/providers/auth_providers.dart';

/// Optimized & Polished Agenda Kalender Majelis Screen (No FAB, Header Action)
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
        title: Text('Hapus Agenda?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Agenda "${event.title}" akan dihapus permanen. Lanjutkan?', style: GoogleFonts.plusJakartaSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Batal', style: GoogleFonts.plusJakartaSans()),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Hapus', style: TextStyle(fontFamily: 'PlusJakartaSans', color: Colors.red, fontWeight: FontWeight.w700)),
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
          content: Text('Agenda berhasil dihapus.', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus agenda. Coba lagi.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final selectedCategory = ref.watch(agendaCategoryFilterProvider);
    final agendaAsync = ref.watch(agendaListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;

    final categories = <String>['Semua', ...AgendaCategory.values];
    final canManage = canManageContent(user);
    final canDelete = canDeleteContent(user);

    final agendaList = agendaAsync.valueOrNull ?? const [];
    final now = DateTime.now();
    final thisMonthCount = agendaList.where((a) {
      final local = a.startDate.toLocal();
      return local.year == now.year && local.month == now.month;
    }).length;

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 16),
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
                  BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        onPressed: () => smartBack(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Agenda Kalender Majelis',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '$thisMonthCount agenda bulan ini • ${agendaList.length} total',
                              style: GoogleFonts.plusJakartaSans(color: AppColors.goldSoft, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      if (canManage) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AgendaFormPage()),
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.goldLuxury.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add_rounded, color: AppColors.goldSoft, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Tambah',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.goldSoft,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Cari agenda majelis atau tanggal...',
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
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.35))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.35))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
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
                        children: categories.map((cat) {
                          final isSelected = selectedCategory == cat;
                          final label = cat == 'Semua' ? 'Semua' : AgendaCategory.labelOf(cat);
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
                                side: BorderSide(color: isSelected ? AppColors.goldSoft : Colors.white.withValues(alpha: 0.2)),
                              ),
                              onSelected: (selected) {
                                ref.read(agendaCategoryFilterProvider.notifier).state = cat;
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
            const SizedBox(height: 8),
            Expanded(
              child: agendaAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.emeraldPrimary)),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text('Gagal memuat agenda', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('Periksa koneksi internet Anda lalu coba lagi.', textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text('Coba Lagi', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldPrimary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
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
                        event.location.toLowerCase().contains(query);
                    return matchesSearch;
                  }).toList();

                  if (filteredList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.calendar_month_outlined, size: 56, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text('Tidak ada agenda ditemukan', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 24),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 32),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldPrimary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text('${agendaList.length}', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.emeraldPrimary)),
                                    Text('Total Agenda', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                                Container(width: 1, height: 28, color: Colors.grey.withValues(alpha: 0.3)),
                                Column(
                                  children: [
                                    Text('$thisMonthCount', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.goldLuxury)),
                                    Text('Bulan Ini', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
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
                          left: 18, right: 18, top: 6, bottom: 32),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final a = filteredList[index];
                        final startDateLocal = a.startDate.toLocal();
                        final categoryColor = _getCategoryColor(a.category);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 52,
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    decoration: BoxDecoration(
                                      color: categoryColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: categoryColor.withValues(alpha: 0.3)),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          startDateLocal.day.toString().padLeft(2, '0'),
                                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: categoryColor, height: 1.1),
                                        ),
                                        Text(
                                          _months[startDateLocal.month - 1].toUpperCase(),
                                          style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: categoryColor, letterSpacing: 0.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          a.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, height: 1.25),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.access_time_rounded, size: 13, color: AppColors.goldLuxury),
                                            const SizedBox(width: 5),
                                            Text(_formatTime(a.startDate), style: GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w600)),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: categoryColor.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                AgendaCategory.labelOf(a.category),
                                                style: GoogleFonts.plusJakartaSans(color: categoryColor, fontSize: 10, fontWeight: FontWeight.w800),
                                              ),
                                            ),
                                            if (!a.isPublished) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                                child: Text('Draft', style: GoogleFonts.plusJakartaSans(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.w800)),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (a.location.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textSecondary),
                                              const SizedBox(width: 5),
                                              Expanded(
                                                child: Text(
                                                  a.location,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (canManage || canDelete)
                                    PopupMenuButton<String>(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary),
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => AgendaFormPage(event: a)));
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
                                                const Icon(Icons.edit_rounded, size: 18, color: Color(0xFF0B6B5E)),
                                                const SizedBox(width: 10),
                                                Text('Edit', style: TextStyle(fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                        if (canDelete)
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                                const SizedBox(width: 10),
                                                Text('Hapus', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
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
      ),
    );
  }
}
