import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../main.dart';
import '../theme/app_theme.dart';

class SemuaLayananBottomSheet extends ConsumerStatefulWidget {
  const SemuaLayananBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => const SemuaLayananBottomSheet(),
    );
  }

  @override
  ConsumerState<SemuaLayananBottomSheet> createState() => _SemuaLayananBottomSheetState();
}

class _SemuaLayananBottomSheetState extends ConsumerState<SemuaLayananBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final simulatedRole = ref.watch(activeRoleProvider);
    final role = (user?.role == UserRole.superAdmin && simulatedRole != 'Jamaah')
        ? simulatedRole
        : (user?.displayRole ?? simulatedRole);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isSuperAdmin = user != null
        ? (user.role == UserRole.superAdmin && role == 'Super Admin')
        : role == 'Super Admin';
    final isKetua = user != null
        ? canAccessRoute('/ketua', user) && (role != 'Jamaah' && role != 'Pengurus' && role != 'Bendahara' && role != 'Sekretaris')
        : (role == 'Ketua' || isSuperAdmin);
    final isPengurus = user != null
        ? canAccessRoute('/agenda', user) && (user.role != UserRole.superAdmin || role != 'Jamaah')
        : (role == 'Pengurus' || role == 'Sekretaris' || role == 'Bendahara' || isKetua);

    // Categorized Modules per Owner Specification
    final List<Map<String, dynamic>> groups = [
      {
        'title': 'GRUP 1 • AKTIVITAS',
        'icon': Icons.event_available_rounded,
        'items': [
          {'label': 'Kegiatan', 'icon': Icons.calendar_month_rounded, 'route': '/kegiatan', 'color': AppColors.emeraldPrimary, 'visible': true},
          {'label': 'Musyawarah', 'icon': Icons.how_to_vote_rounded, 'route': '/polling', 'color': Colors.teal, 'visible': true},
          {'label': 'Agenda', 'icon': Icons.event_note_rounded, 'route': '/agenda', 'color': Colors.teal.shade700, 'visible': isPengurus},
        ],
      },
      {
        'title': 'GRUP 2 • KOMUNITAS',
        'icon': Icons.groups_rounded,
        'items': [
          {'label': 'Data Jamaah', 'icon': Icons.groups_rounded, 'route': '/jamaah', 'color': Colors.teal.shade700, 'visible': true},
          {'label': 'Pengurus', 'icon': Icons.admin_panel_settings_rounded, 'route': '/pengurus', 'color': Colors.deepOrange, 'visible': isPengurus},
          {'label': 'Asatidzah', 'icon': Icons.record_voice_over_rounded, 'route': '/ustadz', 'color': AppColors.greenSecondary, 'visible': true},
          {'label': 'Struktur Org.', 'icon': Icons.account_tree_rounded, 'route': '/struktur', 'color': Colors.indigo, 'visible': true},
        ],
      },
      {
        'title': 'GRUP 3 • KEUANGAN',
        'icon': Icons.account_balance_wallet_rounded,
        'items': [
          {'label': 'Kas Majelis', 'icon': Icons.account_balance_wallet_rounded, 'route': '/kas-donasi', 'color': Colors.amber.shade700, 'visible': true},
          {'label': 'Program Donasi', 'icon': Icons.volunteer_activism_rounded, 'route': '/kas-donasi', 'color': Colors.pinkAccent, 'visible': true},
          {'label': 'Lap. Keuangan', 'icon': Icons.bar_chart_rounded, 'route': '/laporan', 'color': Colors.lightBlue, 'visible': true},
        ],
      },
      {
        'title': 'GRUP 4 • MEDIA',
        'icon': Icons.perm_media_rounded,
        'items': [
          {'label': 'Perpustakaan', 'icon': Icons.auto_stories_rounded, 'route': '/perpustakaan', 'color': AppColors.emeraldPrimary, 'visible': true},
          {'label': 'Al-Qur\'an', 'icon': Icons.menu_book_rounded, 'route': '/quran', 'color': AppColors.goldLuxury, 'visible': true},
          {'label': 'Pustaka Hadits', 'icon': Icons.menu_book_rounded, 'route': '/hadits', 'color': AppColors.goldSoft, 'visible': true},
          {'label': 'Galeri Foto', 'icon': Icons.photo_library_rounded, 'route': '/galeri', 'color': Colors.purple, 'visible': true},
          {'label': 'Pengumuman', 'icon': Icons.campaign_rounded, 'route': '/pengumuman', 'color': Colors.orange, 'visible': true},
          {'label': 'Notifikasi', 'icon': Icons.notifications_rounded, 'route': '/notifikasi', 'color': AppColors.danger, 'visible': true},
        ],
      },
      {
        'title': 'GRUP 5 • ADMINISTRASI',
        'icon': Icons.tune_rounded,
        'items': [
          {'label': 'Panel Ketua', 'icon': Icons.verified_user_rounded, 'route': '/ketua', 'color': AppColors.goldLuxury, 'visible': isKetua},
          {'label': 'Super Admin', 'icon': Icons.tune_rounded, 'route': '/super-admin', 'color': Colors.blueGrey, 'visible': isSuperAdmin},
          {'label': 'Inventaris', 'icon': Icons.inventory_2_rounded, 'route': '/inventaris', 'color': Colors.indigo.shade400, 'visible': isPengurus},
          {'label': 'Pengaturan', 'icon': Icons.settings_rounded, 'route': '/pengaturan', 'color': Colors.grey.shade700, 'visible': true},
          {'label': 'Profil Majelis', 'icon': Icons.mosque_rounded, 'route': '/profil', 'color': AppColors.emeraldPrimary, 'visible': true},
        ],
      },
    ];

    final screenWidth = MediaQuery.of(context).size.width;
    final gridCols = screenWidth > 600 ? 6 : (screenWidth < 360 ? 3 : 4);
    final gridAspect = screenWidth < 360 ? 0.9 : 0.84;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBg : AppColors.lightBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Drag Handle Indicator
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.grid_view_rounded, color: AppColors.emeraldPrimary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Semua Layanan Majelis',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Kategori Layanan • Akses Role: $role',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Search Filter Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val.toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari layanan atau modul...',
                    hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.emeraldPrimary),
                    filled: true,
                    fillColor: isDark ? AppColors.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.emeraldPrimary.withValues(alpha: 0.2)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.emeraldPrimary.withValues(alpha: 0.2)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Grouped Module Grid List
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: groups.length,
                  itemBuilder: (context, gIndex) {
                    final group = groups[gIndex];
                    final String groupTitle = group['title'];
                    final IconData groupIcon = group['icon'];
                    final List allItems = group['items'];

                    final visibleItems = allItems.where((item) {
                      final isVisible = item['visible'] as bool;
                      final label = (item['label'] as String).toLowerCase();
                      final matchesSearch = _searchQuery.isEmpty || label.contains(_searchQuery);
                      return isVisible && matchesSearch;
                    }).toList();

                    if (visibleItems.isEmpty) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Icon(groupIcon, size: 16, color: AppColors.goldLuxury),
                              const SizedBox(width: 8),
                              Text(
                                groupTitle,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: AppColors.emeraldPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: visibleItems.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: gridCols,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 12,
                            childAspectRatio: gridAspect,
                          ),
                          itemBuilder: (context, i) {
                            final item = visibleItems[i];
                            final label = item['label'] as String;
                            final icon = item['icon'] as IconData;
                            final route = item['route'] as String;
                            final color = item['color'] as Color;

                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(
                                  color: color.withValues(alpha: 0.2),
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  Navigator.pop(context);
                                  context.push(route);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Icon(icon, color: color, size: 22),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        label,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
