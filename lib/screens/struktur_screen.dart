// ============================================================================
// STRUKTUR ORGANISASI MAJELIS — Mode Bagan Struktur & Mode Daftar Pengurus
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/error/failure.dart';
import '../features/agenda/providers/agenda_providers.dart' show canManageContent;
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart';
import '../features/struktur/domain/entities/organization_member_entity.dart';
import '../features/struktur/pages/organization_form_page.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

/// Helper untuk menghasilkan inisial nama pengurus (misal: "Ustadzah Hj. Khadijah" -> "KH")
String getInitials(String name) {
  if (name.trim().isEmpty) return 'M';
  final cleanName = name
      .replaceAll(
        RegExp(
          r'^(Ustadz|Ustadzah|Ust\.|Ibu|Bapak|Pak|Hj\.|H\.|S\.Pd|M\.Pd|S\.Ag|Dr\.|Dra\.|Ir\.)\s*',
          caseSensitive: false,
        ),
        '',
      )
      .trim();

  final parts =
      cleanName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'M';
  if (parts.length == 1) {
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
}

/// Helper deskripsi tugas & tanggung jawab posisi/jabatan
String getRoleDuty(String position) {
  final posLower = position.toLowerCase();
  if (posLower.contains('ketua')) {
    return 'Memimpin organisasi majelis, mengarahkan program kerja keumatan, dan mengambil keputusan strategis.';
  } else if (posLower.contains('sekretaris')) {
    return 'Mengelola administrasi organisasi, surat-menyurat resmi, notulensi rapat, dan arsip data majelis.';
  } else if (posLower.contains('bendahara')) {
    return 'Mengelola keuangan kas majelis, pencatatan donasi, dan penyusunan laporan keuangan transparan.';
  } else if (posLower.contains('pembina') ||
      posLower.contains('penasehat') ||
      posLower.contains('penasihat')) {
    return 'Memberikan arahan spiritual, nasihat keagamaan, dan pembinaan berkala bagi seluruh pengurus.';
  } else if (posLower.contains('dakwah') || posLower.contains('kajian')) {
    return 'Mengkoordinasi kegiatan pengajian, jadwal penceramah, materi kajian, dan syiar dakwah keumatan.';
  } else if (posLower.contains('sosial') || posLower.contains('humas')) {
    return 'Mengkoordinasi kegiatan santunan, bakti sosial, silaturahmi warga, dan komunikasi antar jamaah.';
  } else if (posLower.contains('perlengkapan') || posLower.contains('logistik')) {
    return 'Bertanggung jawab atas inventaris, fasilitas tempat, serta kelengkapan sarana ibadah majelis.';
  } else {
    return 'Bertanggung jawab dalam mendukung pelaksanaan program kerja dan pelayanan jamaah majelis.';
  }
}

// ----------------------------------------------------------------------------
// DELEGATE STICKY MODE SWITCHER (BAGAN STRUKTUR | DAFTAR PENGURUS)
// ----------------------------------------------------------------------------
class _StickyModeSwitcherDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyModeSwitcherDelegate({required this.child, this.height = 46.0});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant _StickyModeSwitcherDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}

class StrukturScreen extends ConsumerStatefulWidget {
  const StrukturScreen({super.key});

  @override
  ConsumerState<StrukturScreen> createState() => _StrukturScreenState();
}

class _StrukturScreenState extends ConsumerState<StrukturScreen> {
  String _selectedCategory = 'Semua';
  // Mode "Bagan Struktur" sebagai tampilan utama default untuk warga
  bool _isStructureView = true;
  String? _expandedMemberId;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _openForm({OrganizationMember? member}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => OrganizationFormPage(member: member)),
    );
    if (saved == true) {
      ref.invalidate(organizationMembersProvider);
    }
  }

  Future<void> _confirmDelete(OrganizationMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Pengurus?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Anggota struktur "${member.name} (${member.position})" akan dihapus permanen dari sistem. Lanjutkan?',
          style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(
              'Batal',
              style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(
              'Hapus',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(organizationRepositoryProvider).deleteMember(member.id);
      ref.invalidate(organizationMembersProvider);
      _showSnack('Anggota struktur berhasil dihapus.');
    } catch (e) {
      _showSnack(
        e is Failure ? e.message : 'Gagal menghapus anggota struktur.',
        isError: true,
      );
    }
  }

  void _showRoleGuideSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCard
                : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.info_rounded,
                        color: AppColors.goldLuxury, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Siapa Mengurus Apa?',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Panduan fungsi dan tugas kepengurusan Majelis Ta\'lim Raudhatul Jannah',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Divider(height: 24),
                _roleGuideItem(
                  'Ketua Majelis',
                  'Memimpin organisasi, mengarahkan program kerja, dan mengambil keputusan strategis.',
                ),
                _roleGuideItem(
                  'Sekretaris',
                  'Mengelola administrasi, surat-menyurat resmi, dan dokumentasi rapat majelis.',
                ),
                _roleGuideItem(
                  'Bendahara',
                  'Mengelola kas, donasi, laporan keuangan transparan, dan pencatatan kas.',
                ),
                _roleGuideItem(
                  'Pembina / Penasehat',
                  'Memberikan arahan spiritual, nasihat keagamaan, dan pembinaan berkala bagi pengurus.',
                ),
                _roleGuideItem(
                  'Koordinator Bidang',
                  'Mengelola program teknis seperti dakwah, kajian, sosial, dan perlengkapan.',
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emeraldPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Mengerti',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleGuideItem(String role, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.emeraldPrimary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  desc,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMemberDetailModal(
      BuildContext context, OrganizationMember member, bool canManage) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color accentColor = AppColors.emeraldPrimary;
    final posLower = member.position.toLowerCase();
    if (posLower.contains('pembina') || posLower.contains('penasihat')) {
      accentColor = AppColors.goldLuxury;
    } else if (posLower.contains('ketua')) {
      accentColor = AppColors.goldLuxury;
    } else if (posLower.contains('koordinator') || posLower.contains('bidang')) {
      accentColor = Colors.teal;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildAvatarWidget(member, accentColor, size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              member.position,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            member.name,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Periode Jabatan Elegan
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.goldLuxury.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.goldLuxury.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.date_range_rounded,
                        color: AppColors.goldLuxury,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PERIODE JABATAN AKTIF',
                            style: GoogleFonts.inter(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.goldLuxury,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            member.period.isEmpty ? '2025 - 2028' : member.period,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tugas & Tanggung Jawab',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  getRoleDuty(member.position),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                if (canManage)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.emeraldPrimary,
                            side: const BorderSide(
                                color: AppColors.emeraldPrimary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            _openForm(member: member);
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.danger,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            _confirmDelete(member);
                          },
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Hapus'),
                        ),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          size: 18),
                      label: const Text('Tutup'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isSmallScreen = mediaQuery.size.width < 400;

    final user = ref.watch(authStateProvider).valueOrNull;
    final canManage = canManageContent(user);

    final categories = const ['Semua', 'Pembina', 'Inti', 'Bidang'];
    final membersAsync = ref.watch(organizationMembersProvider);
    final allMembers = membersAsync.valueOrNull ?? const [];

    final filteredList = allMembers.where((member) {
      final matchesCategory =
          _selectedCategory == 'Semua' || member.category == _selectedCategory;
      final query = _searchController.text.toLowerCase();
      final matchesSearch =
          member.position.toLowerCase().contains(query) ||
              member.name.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      // FAB DIHILANGKAN (Tombol Tambah Pengurus dipindah ke Header Top Bar actions)
      floatingActionButton: null,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          final showSearchAndFilter = !_isStructureView;

          return [
            // 1. COLLAPSIBLE SLIVER APP BAR (Header Mengecil Otomatis Saat Scroll)
            SliverAppBar(
              expandedHeight: showSearchAndFilter
                  ? (isSmallScreen ? 166.0 : 176.0)
                  : (isSmallScreen ? 58.0 : 64.0),
              collapsedHeight: isSmallScreen ? 58.0 : 64.0,
              pinned: true,
              elevation: innerBoxIsScrolled ? 2 : 0,
              scrolledUnderElevation: 2,
              backgroundColor: AppColors.emeraldDark,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 22),
                onPressed: () => smartBack(context),
              ),
              title: Text(
                'Struktur Organisasi',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              actions: [
                if (canManage)
                  InkWell(
                    onTap: () => _openForm(),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.goldLuxury,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_add_rounded,
                              color: Colors.black87, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Tambah',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.black87,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                InkWell(
                  onTap: () => _showRoleGuideSheet(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.goldLuxury.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.goldLuxury),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: AppColors.goldSoft, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'Panduan',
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
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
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
                      ),
                    ),
                    if (showSearchAndFilter)
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 46, 16, 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Search Bar Dinamis (Hanya Mode Daftar)
                              SizedBox(
                                height: 36,
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (val) => setState(() {}),
                                  style: GoogleFonts.inter(
                                      fontSize: 12.5, color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Cari jabatan / pengurus...',
                                    hintStyle: GoogleFonts.inter(
                                        color: Colors.white60, fontSize: 12),
                                    prefixIcon: const Icon(Icons.search_rounded,
                                        color: AppColors.goldLuxury, size: 17),
                                    filled: true,
                                    fillColor:
                                        Colors.black.withValues(alpha: 0.2),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: AppColors.goldLuxury
                                            .withValues(alpha: 0.4),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: AppColors.goldLuxury
                                            .withValues(alpha: 0.4),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.goldLuxury),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Filter Dinamis
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: categories.map((cat) {
                                    final isSelected =
                                        _selectedCategory == cat;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: Text(cat),
                                        selected: isSelected,
                                        selectedColor: AppColors.goldLuxury,
                                        backgroundColor: Colors.black
                                            .withValues(alpha: 0.25),
                                        labelStyle: GoogleFonts.inter(
                                          color: isSelected
                                              ? Colors.black87
                                              : Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 0),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          side: BorderSide(
                                            color: isSelected
                                                ? AppColors.goldLuxury
                                                : Colors.white
                                                    .withValues(alpha: 0.2),
                                          ),
                                        ),
                                        onSelected: (selected) {
                                          setState(
                                              () => _selectedCategory = cat);
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 2. STICKY PINNED MODE SWITCHER BAR (Bagan Struktur | Daftar Pengurus)
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyModeSwitcherDelegate(
                height: isSmallScreen ? 44.0 : 48.0,
                child: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _isStructureView = true);
                            },
                            borderRadius: BorderRadius.circular(11),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _isStructureView
                                    ? AppColors.goldLuxury
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.account_tree_rounded,
                                    size: 15,
                                    color: _isStructureView
                                        ? Colors.black87
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Bagan Struktur',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _isStructureView
                                          ? Colors.black87
                                          : AppColors.textSecondary,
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
                              setState(() => _isStructureView = false);
                            },
                            borderRadius: BorderRadius.circular(11),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: !_isStructureView
                                    ? AppColors.goldLuxury
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.format_list_bulleted_rounded,
                                    size: 15,
                                    color: !_isStructureView
                                        ? Colors.black87
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Daftar Pengurus',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: !_isStructureView
                                          ? Colors.black87
                                          : AppColors.textSecondary,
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
                ),
              ),
            ),
          ];
        },
        body: RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(organizationMembersProvider),
          child: membersAsync.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.emeraldPrimary,
                  ),
                )
              : membersAsync.hasError
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.wifi_off_rounded,
                              size: 52, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat data pengurus.',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => ref.invalidate(
                                organizationMembersProvider),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : _isStructureView
                      ? _InteractiveOrgTree(
                          members: allMembers,
                          canManage: canManage,
                          onEdit: (m) => _openForm(member: m),
                          onShowDetail: (m) => _showMemberDetailModal(
                              context, m, canManage),
                        )
                      : filteredList.isEmpty
                          ? ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: [
                                const SizedBox(height: 100),
                                Center(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.account_tree_outlined,
                                        size: 56,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Tidak ada pengurus ditemukan',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                  16, 8, 16, 24),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final p = filteredList[index];
                                final isExpanded =
                                    _expandedMemberId == p.id;
                                return _OrgMemberTile(
                                  member: p,
                                  canManage: canManage,
                                  isExpanded: isExpanded,
                                  onToggleExpand: () {
                                    setState(() {
                                      if (_expandedMemberId == p.id) {
                                        _expandedMemberId = null;
                                      } else {
                                        _expandedMemberId = p.id;
                                      }
                                    });
                                  },
                                  onEdit: () => _openForm(member: p),
                                  onDelete: () => _confirmDelete(p),
                                );
                              },
                            ),
        ),
      ),
    );
  }
}

/// Avatar helper widget (foto profil atau inisial avatar)
Widget _buildAvatarWidget(OrganizationMember p, Color accentColor,
    {double size = 52}) {
  if (p.photoUrl.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.3),
      child: Image.network(
        p.photoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            _buildInitialAvatar(p.name, accentColor, size: size),
      ),
    );
  }
  return _buildInitialAvatar(p.name, accentColor, size: size);
}

Widget _buildInitialAvatar(String name, Color accentColor,
    {double size = 52}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accentColor.withValues(alpha: 0.28),
          accentColor.withValues(alpha: 0.12),
        ],
      ),
      borderRadius: BorderRadius.circular(size * 0.3),
      border: Border.all(
        color: accentColor.withValues(alpha: 0.5),
        width: 1.2,
      ),
    ),
    child: Center(
      child: Text(
        getInitials(name),
        style: GoogleFonts.poppins(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          color: accentColor,
        ),
      ),
    ),
  );
}

/// Org Member Tile for Mode Daftar (dengan animasi expand & dropdown menu ⋮)
class _OrgMemberTile extends StatelessWidget {
  const _OrgMemberTile({
    required this.member,
    required this.canManage,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onEdit,
    required this.onDelete,
  });

  final OrganizationMember member;
  final bool canManage;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = member;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Hierarchy color mapping
    Color accentColor = AppColors.emeraldPrimary;
    final posLower = p.position.toLowerCase();
    if (posLower.contains('pembina') || posLower.contains('penasihat')) {
      accentColor = AppColors.goldLuxury;
    } else if (posLower.contains('ketua')) {
      accentColor = AppColors.goldLuxury;
    } else if (posLower.contains('koordinator') || posLower.contains('bidang')) {
      accentColor = Colors.teal;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accentColor.withValues(alpha: isExpanded ? 0.8 : 0.4),
            width: posLower.contains('ketua') || isExpanded ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: isDark ? 0.08 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          onTap: onToggleExpand,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Avatar + Position Badge (TANPA PEMOTONGAN) + Name + Dropdown Menu ⋮
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAvatarWidget(p, accentColor, size: 50),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Badge Jabatan TANPA PEMOTONGAN
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              p.position,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Dropdown menu (⋮) untuk Edit dan Hapus
                    if (canManage)
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded,
                            size: 20, color: AppColors.textSecondary),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onSelected: (value) {
                          if (value == 'edit') {
                            onEdit();
                          } else if (value == 'delete') {
                            onDelete();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined,
                                    size: 18, color: AppColors.emeraldPrimary),
                                SizedBox(width: 10),
                                Text('Edit Pengurus'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded,
                                    size: 18, color: AppColors.danger),
                                SizedBox(width: 10),
                                Text('Hapus Pengurus'),
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                  ],
                ),

                // Animasi Expand ketika pengguna membuka detail pengurus
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(height: 18),
                      // Information Periode Jabatan Elegan
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.goldLuxury.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.goldLuxury.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.date_range_rounded,
                              size: 16,
                              color: AppColors.goldLuxury,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PERIODE JABATAN AKTIF',
                                  style: GoogleFonts.inter(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldLuxury,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Text(
                                  p.period.isEmpty ? '2025 - 2028' : p.period,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tugas & Tanggung Jawab',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        getRoleDuty(p.position),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 250),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mode 1 (Utama): Responsive Interactive Organization Tree (AUTO-FIT & AUTO-CENTER OVERVIEW)
class _InteractiveOrgTree extends StatefulWidget {
  const _InteractiveOrgTree({
    required this.members,
    required this.canManage,
    required this.onEdit,
    required this.onShowDetail,
  });

  final List<OrganizationMember> members;
  final bool canManage;
  final ValueChanged<OrganizationMember> onEdit;
  final ValueChanged<OrganizationMember> onShowDetail;

  @override
  State<_InteractiveOrgTree> createState() => _InteractiveOrgTreeState();
}

class _InteractiveOrgTreeState extends State<_InteractiveOrgTree> {
  final TransformationController _transformationController =
      TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetView() {
    setState(() {
      _transformationController.value = Matrix4.identity();
    });
  }

  void _zoomIn() {
    setState(() {
      _transformationController.value =
          _transformationController.value.scaled(1.2, 1.2, 1.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _transformationController.value =
          _transformationController.value.scaled(0.8, 0.8, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pembina =
        widget.members.where((m) => m.category == 'Pembina').toList();
    final inti = widget.members.where((m) => m.category == 'Inti').toList();
    final bidang =
        widget.members.where((m) => m.category == 'Bidang').toList();

    // Pisahkan Ketua vs Pengurus Inti Lainnya (Sekretaris & Bendahara)
    final ketuaList = inti
        .where((m) => m.position.toLowerCase().contains('ketua'))
        .toList();
    final otherInti = inti
        .where((m) => !m.position.toLowerCase().contains('ketua'))
        .toList();

    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _transformationController,
          boundaryMargin: const EdgeInsets.symmetric(horizontal: 600, vertical: 500),
          minScale: 0.4,
          maxScale: 3.0,
          constrained: false,
          child: Container(
            width: 1000,
            padding: const EdgeInsets.fromLTRB(50, 40, 50, 160),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. LEVEL 1: PEMBINA & PENASEHAT
                if (pembina.isNotEmpty) ...[
                  _TreeLevelHeader(
                    title: 'PEMBINA & PENASEHAT',
                    color: AppColors.goldLuxury,
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: pembina
                          .map((m) => _OrgNodeCard(
                                member: m,
                                color: AppColors.goldLuxury,
                                canManage: widget.canManage,
                                onEdit: widget.onEdit,
                                onTap: () => widget.onShowDetail(m),
                                compact: true,
                              ))
                          .toList(),
                    ),
                  ),
                  _buildConnectorLine(),
                ],

                // 2. LEVEL 2: KETUA MAJELIS (AUTO CENTER OVERVIEW FOKUS UTAMA)
                if (ketuaList.isNotEmpty) ...[
                  _TreeLevelHeader(
                    title: 'KETUA MAJELIS',
                    color: AppColors.goldLuxury,
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: ketuaList
                          .map((m) => _OrgNodeCard(
                                member: m,
                                color: AppColors.goldLuxury,
                                canManage: widget.canManage,
                                onEdit: widget.onEdit,
                                onTap: () => widget.onShowDetail(m),
                                isHero: true,
                              ))
                          .toList(),
                    ),
                  ),
                  _buildConnectorLine(),
                ],

                // 3. LEVEL 3: SEKRETARIS & BENDAHARA (RESPONSIF SIDE-BY-SIDE)
                if (otherInti.isNotEmpty) ...[
                  _TreeLevelHeader(
                    title: 'SEKRETARIS & BENDAHARA',
                    color: AppColors.emeraldPrimary,
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: otherInti
                          .map((m) => _OrgNodeCard(
                                member: m,
                                color: AppColors.emeraldPrimary,
                                canManage: widget.canManage,
                                onEdit: widget.onEdit,
                                onTap: () => widget.onShowDetail(m),
                                compact: true,
                              ))
                          .toList(),
                    ),
                  ),
                  if (bidang.isNotEmpty) _buildConnectorLine(),
                ],

                // 4. LEVEL 4: KOORDINATOR BIDANG
                if (bidang.isNotEmpty) ...[
                  _TreeLevelHeader(
                    title: 'KOORDINATOR BIDANG',
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: bidang
                          .map((m) => _OrgNodeCard(
                                member: m,
                                color: Colors.teal,
                                canManage: widget.canManage,
                                onEdit: widget.onEdit,
                                onTap: () => widget.onShowDetail(m),
                                compact: true,
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Minimap Navigasi (Pusatkan Bagan & Control Zoom)
        Positioned(
          left: 14,
          bottom: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E293B)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.goldLuxury.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: _resetView,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.center_focus_strong_rounded,
                          size: 16,
                          color: AppColors.goldLuxury,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Pusatkan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emeraldPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 14,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                  icon: const Icon(Icons.zoom_in_rounded,
                      size: 18, color: AppColors.emeraldPrimary),
                  onPressed: _zoomIn,
                  tooltip: 'Perbesar',
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                  icon: const Icon(Icons.zoom_out_rounded,
                      size: 18, color: AppColors.textSecondary),
                  onPressed: _zoomOut,
                  tooltip: 'Perkecil',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectorLine() {
    return Column(
      children: [
        const SizedBox(height: 6),
        Container(
          width: 2,
          height: 18,
          color: AppColors.goldLuxury.withValues(alpha: 0.6),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _TreeLevelHeader extends StatelessWidget {
  const _TreeLevelHeader({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _OrgNodeCard extends StatelessWidget {
  const _OrgNodeCard({
    required this.member,
    required this.color,
    required this.canManage,
    required this.onEdit,
    required this.onTap,
    this.compact = false,
    this.isHero = false,
  });

  final OrganizationMember member;
  final Color color;
  final bool canManage;
  final ValueChanged<OrganizationMember> onEdit;
  final VoidCallback onTap;
  final bool compact;
  final bool isHero;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Ukuran responsif presisi agar Pembina, Ketua, Sekretaris & Bendahara langsung Muat di Layar HP
    final cardWidth = isHero ? 190.0 : (compact ? 150.0 : 165.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: cardWidth,
        padding: EdgeInsets.all(isHero ? 12 : 9),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHero ? AppColors.goldLuxury : color.withValues(alpha: 0.6),
            width: isHero ? 1.8 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isHero ? AppColors.goldLuxury : color)
                  .withValues(alpha: isHero ? 0.2 : 0.08),
              blurRadius: isHero ? 10 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildAvatarWidget(
              member,
              color,
              size: isHero ? 48 : 38,
            ),
            const SizedBox(height: 6),
            // Badge Jabatan TANPA PEMOTONGAN
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                member.position,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isHero ? 10.5 : 9.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              member.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: isHero ? 12.5 : 11.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            // Periode Jabatan Elegan
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.goldLuxury.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                member.period.isEmpty ? '2025 - 2028' : member.period,
                style: GoogleFonts.poppins(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLuxury,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
