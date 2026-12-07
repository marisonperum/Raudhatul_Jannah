// ============================================================================
// SEMUA SDM MAJELIS — Directory & Struktur Organisasi Majelis Ta'lim
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/jamaah/domain/entities/jamaah_member_entity.dart';
import '../features/jamaah/providers/jamaah_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

class JamaahScreen extends ConsumerStatefulWidget {
  const JamaahScreen({super.key});

  @override
  ConsumerState<JamaahScreen> createState() => _JamaahScreenState();
}

class _JamaahScreenState extends ConsumerState<JamaahScreen> {
  String _selectedFilter = 'Semua'; // Semua | Pengurus | Jamaah | Aktif | Pending | Nonaktif
  bool _isStructureView = false; // false = Mode Daftar | true = Mode Struktur
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _filters = [
    'Semua',
    'Pengurus',
    'Jamaah',
    'Aktif',
    'Pending',
    'Nonaktif',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSdmDetail(BuildContext context, JamaahMember member) {
    final j = member;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeColor = j.isAktif
        ? AppColors.success
        : (j.isPending ? AppColors.warning : AppColors.textSecondary);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Header SDM: Avatar, Nama, Role & Status Badge
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: j.isLeader
                        ? AppColors.goldLuxury.withValues(alpha: 0.2)
                        : (j.isExecutive
                            ? AppColors.emeraldPrimary.withValues(alpha: 0.15)
                            : Colors.grey.withValues(alpha: 0.12)),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: j.isLeader ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                      width: j.isLeader ? 2 : 1,
                    ),
                  ),
                  child: Icon(
                    j.isLeader
                        ? Icons.workspace_premium_rounded
                        : (j.isExecutive ? Icons.stars_rounded : Icons.person_rounded),
                    color: j.isLeader ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.name,
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        j.displayPosition,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: j.isLeader ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              j.statusLabel,
                              style: GoogleFonts.plusJakartaSans(
                                color: badgeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              j.badgeTag,
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.emeraldPrimary,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Ringkasan Informasi Penting (Sesuai Spesifikasi Owner)
            _detailRow(Icons.badge_outlined, 'Role / Jabatan', j.displayPosition),
            const SizedBox(height: 12),
            _detailRow(Icons.check_circle_outline_rounded, 'Status Keanggotaan', j.statusLabel),
            const SizedBox(height: 12),
            _detailRow(Icons.phone_outlined, 'Nomor Telepon', j.displayPhone),
            const SizedBox(height: 12),
            _detailRow(Icons.location_on_outlined, 'Alamat', j.displayAddress),

            const SizedBox(height: 22),

            // Tombol "Tutup"
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emeraldPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.emeraldPrimary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;
    final jamaahAsync = ref.watch(jamaahListProvider);
    final allSdm = jamaahAsync.valueOrNull ?? const [];

    // Filter Logic
    final filteredList = allSdm.where((item) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = item.name.toLowerCase().contains(query) ||
          item.displayPosition.toLowerCase().contains(query);

      bool matchesFilter = true;
      if (_selectedFilter == 'Pengurus') {
        matchesFilter = item.isExecutive && !item.isHidden;
      } else if (_selectedFilter == 'Jamaah') {
        matchesFilter = !item.isExecutive && !item.isHidden;
      } else if (_selectedFilter == 'Aktif') {
        matchesFilter = item.isAktif;
      } else if (_selectedFilter == 'Pending') {
        matchesFilter = item.isPending;
      } else if (_selectedFilter == 'Nonaktif') {
        matchesFilter = item.isNonaktif;
      } else {
        matchesFilter = !item.isHidden;
      }

      return matchesSearch && matchesFilter;
    }).toList();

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
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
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
                              'Jamaah',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Direktori & Anggota Jamaah',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.goldSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // View Mode Toggle (Daftar vs Struktur)
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _isStructureView = false);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: !_isStructureView ? AppColors.goldLuxury : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.format_list_bulleted_rounded,
                                  size: 16,
                                  color: !_isStructureView ? Colors.black87 : Colors.white70,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _isStructureView = true);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _isStructureView ? AppColors.goldLuxury : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.account_tree_rounded,
                                  size: 16,
                                  color: _isStructureView ? Colors.black87 : Colors.white70,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search Bar
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Cari nama SDM atau jabatan...',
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
                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: _filters.map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(filter),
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
                              setState(() => _selectedFilter = filter);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Main Body Content
            Expanded(
              child: jamaahAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat data SDM majelis.',
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emeraldPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => ref.invalidate(jamaahListProvider),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text('Coba Lagi', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
                data: (allData) {
                  if (filteredList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.groups_outlined, size: 56, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            _searchController.text.isNotEmpty
                                ? 'Tidak ada SDM ditemukan'
                                : 'Belum ada data SDM majelis.',
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_isStructureView) {
                    return RefreshIndicator(
                      onRefresh: () async => ref.invalidate(jamaahListProvider),
                      child: _StructureTreeListView(
                        filteredMembers: filteredList,
                        onSelectMember: (m) => _showSdmDetail(context, m),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(jamaahListProvider),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final member = filteredList[index];
                        return _SdmMemberTile(
                          member: member,
                          onTap: () => _showSdmDetail(context, member),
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

/// Sdm Member Card Tile
class _SdmMemberTile extends StatelessWidget {
  const _SdmMemberTile({
    required this.member,
    required this.onTap,
  });

  final JamaahMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final j = member;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = j.isAktif
        ? AppColors.success
        : (j.isPending ? AppColors.warning : AppColors.textSecondary);

    // Styling according to hierarchy ranking
    BoxBorder border;
    Color cardBgColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    if (j.isLeader) {
      // Ketua Majelis: Gold Premium Border + Soft Gold Glow
      border = Border.all(color: AppColors.goldLuxury, width: 2);
      cardBgColor = isDark
          ? const Color(0xFF2D2612)
          : AppColors.goldLuxury.withValues(alpha: 0.08);
    } else if (j.isCoreExecutive) {
      // Pengurus Inti: Emerald + Gold Border
      border = Border.all(color: AppColors.emeraldPrimary, width: 1.5);
      cardBgColor = isDark
          ? const Color(0xFF0D2823)
          : AppColors.emeraldPrimary.withValues(alpha: 0.05);
    } else if (j.isExecutive) {
      // Pengurus: Hijau Emerald
      border = Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.5));
    } else {
      // Jamaah: Netral
      border = Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(18),
          border: border,
          boxShadow: [
            BoxShadow(
              color: j.isLeader
                  ? AppColors.goldLuxury.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: j.isLeader ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Avatar with Ranking Badge
                  Stack(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: j.isLeader
                              ? AppColors.goldLuxury.withValues(alpha: 0.25)
                              : (j.isExecutive
                                  ? AppColors.emeraldPrimary.withValues(alpha: 0.15)
                                  : Colors.grey.withValues(alpha: 0.12)),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          j.isLeader
                              ? Icons.workspace_premium_rounded
                              : (j.isExecutive ? Icons.stars_rounded : Icons.person_rounded),
                          color: j.isLeader ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                          size: 26,
                        ),
                      ),
                      if (j.isLeader)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppColors.goldLuxury,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.star_rounded, size: 10, color: Colors.black87),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                j.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                j.statusLabel,
                                style: GoogleFonts.plusJakartaSans(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              j.displayPosition,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: j.isLeader
                                    ? AppColors.goldLuxury
                                    : (j.isExecutive ? AppColors.emeraldPrimary : AppColors.textSecondary),
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (j.isLeader)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.goldLuxury.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Pimpinan Majelis',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldLuxury,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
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
}

/// Mode Struktur Tree List View Component
class _StructureTreeListView extends StatelessWidget {
  const _StructureTreeListView({
    required this.filteredMembers,
    required this.onSelectMember,
  });

  final List<JamaahMember> filteredMembers;
  final ValueChanged<JamaahMember> onSelectMember;

  @override
  Widget build(BuildContext context) {
    final pimpinan = filteredMembers.where((m) => m.hierarchyRank <= 2).toList();
    final pengurusInti = filteredMembers.where((m) => m.hierarchyRank >= 3 && m.hierarchyRank <= 5).toList();
    final pengurusDivisi = filteredMembers.where((m) => m.hierarchyRank >= 6 && m.hierarchyRank <= 8).toList();
    final jamaahMembers = filteredMembers.where((m) => m.hierarchyRank == 9).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
      children: [
        if (pimpinan.isNotEmpty)
          _StructureGroupSection(
            title: 'Pimpinan Majelis',
            icon: Icons.workspace_premium_rounded,
            iconColor: AppColors.goldLuxury,
            members: pimpinan,
            onSelectMember: onSelectMember,
          ),
        if (pengurusInti.isNotEmpty)
          _StructureGroupSection(
            title: 'Pengurus Inti & Imam',
            icon: Icons.stars_rounded,
            iconColor: AppColors.emeraldPrimary,
            members: pengurusInti,
            onSelectMember: onSelectMember,
          ),
        if (pengurusDivisi.isNotEmpty)
          _StructureGroupSection(
            title: 'Koordinator & Pengurus',
            icon: Icons.verified_user_rounded,
            iconColor: AppColors.emeraldPrimary,
            members: pengurusDivisi,
            onSelectMember: onSelectMember,
          ),
        if (jamaahMembers.isNotEmpty)
          _StructureGroupSection(
            title: 'Anggota Jamaah Majelis',
            icon: Icons.people_outline_rounded,
            iconColor: AppColors.textSecondary,
            members: jamaahMembers,
            onSelectMember: onSelectMember,
          ),
      ],
    );
  }
}

/// Structure Group Card Section Component
class _StructureGroupSection extends StatelessWidget {
  const _StructureGroupSection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.members,
    required this.onSelectMember,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<JamaahMember> members;
  final ValueChanged<JamaahMember> onSelectMember;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${members.length}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: iconColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...members.map((m) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tree Branch Visual Guide
                Container(
                  width: 20,
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      Container(width: 2, height: 28, color: iconColor.withValues(alpha: 0.3)),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: iconColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SdmMemberTile(
                    member: m,
                    onTap: () => onSelectMember(m),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
