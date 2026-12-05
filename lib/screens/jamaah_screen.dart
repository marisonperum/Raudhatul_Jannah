import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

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
  String _selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showJamaahDetail(BuildContext context, JamaahMember j) {
    final badgeColor = j.isAktif
        ? AppColors.success
        : (j.isPending ? AppColors.warning : AppColors.textSecondary);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkCard
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor:
                      AppColors.emeraldPrimary.withValues(alpha: 0.15),
                  child: const Icon(Icons.person_rounded,
                      color: AppColors.emeraldPrimary, size: 34),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.name,
                        style: GoogleFonts.poppins(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          j.statusLabel,
                          style: GoogleFonts.inter(
                              color: badgeColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _detailRow(Icons.email_outlined, 'Email', j.displayEmail),
            const SizedBox(height: 12),
            _detailRow(Icons.phone_outlined, 'Nomor Telepon', j.displayPhone),
            const SizedBox(height: 12),
            _detailRow(
                Icons.calendar_today_rounded,
                'Tanggal Bergabung',
                j.createdAt != null
                    ? DateFormat('dd MMM yyyy', 'id_ID')
                        .format(j.createdAt!.toLocal())
                    : '-'),
            const SizedBox(height: 12),
            _detailRow(Icons.fingerprint_rounded, 'ID Anggota', j.rowId),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.emeraldPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text('Tutup',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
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
              Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = const ['Semua', 'Aktif', 'Pending', 'Nonaktif'];
    final jamaahAsync = ref.watch(jamaahListProvider);
    final allJamaah = jamaahAsync.valueOrNull ?? const [];

    final filteredList = allJamaah.where((item) {
      final matchesCategory = _selectedCategory == 'Semua' ||
          item.statusLabel == _selectedCategory;
      final query = _searchController.text.toLowerCase();
      final matchesSearch = item.name.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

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
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                      onPressed: () => smartBack(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data Jamaah Majelis',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.goldLuxury
                                .withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        '${allJamaah.length} Anggota',
                        style: GoogleFonts.inter(
                          color: AppColors.goldSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Cari nama jamaah...',
                    hintStyle: GoogleFonts.inter(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.goldLuxury),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                          color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                          color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide:
                          const BorderSide(color: AppColors.goldLuxury),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.goldLuxury,
                          backgroundColor:
                              Colors.black.withValues(alpha: 0.25),
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.black87 : Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.goldLuxury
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
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List of Jamaah
          Expanded(
            child: jamaahAsync.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.emeraldPrimary,
                    ),
                  )
                : jamaahAsync.hasError
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wifi_off_rounded,
                                size: 56, color: AppColors.textSecondary),
                            const SizedBox(height: 12),
                            Text(
                              'Gagal memuat data jamaah.',
                              style: GoogleFonts.poppins(
                                  fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () =>
                                  ref.invalidate(jamaahListProvider),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    : filteredList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.groups_outlined,
                                    size: 56, color: AppColors.textSecondary),
                                const SizedBox(height: 12),
                                Text(
                                  allJamaah.isEmpty
                                      ? 'Belum ada data jamaah.'
                                      : 'Tidak ada jamaah ditemukan',
                                  style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () async =>
                                ref.invalidate(jamaahListProvider),
                            child: ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final j = filteredList[index];
                                final badgeColor = j.isAktif
                                    ? AppColors.success
                                    : (j.isPending
                                        ? AppColors.warning
                                        : AppColors.textSecondary);

                                return Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 16),
                                  child: Card(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () =>
                                          _showJamaahDetail(context, j),
                                      child: Padding(
                                        padding: const EdgeInsets.all(18),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 26,
                                              backgroundColor: AppColors
                                                  .emeraldPrimary
                                                  .withValues(alpha: 0.15),
                                              child: const Icon(
                                                Icons.person_rounded,
                                                color:
                                                    AppColors.emeraldPrimary,
                                                size: 28,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      j.name,
                                                      style: GoogleFonts
                                                          .poppins(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 8,
                                                            vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: badgeColor
                                                          .withValues(
                                                              alpha: 0.15),
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(10),
                                                    ),
                                                    child: Text(
                                                      j.statusLabel,
                                                      style: GoogleFonts
                                                          .inter(
                                                        color: badgeColor,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
