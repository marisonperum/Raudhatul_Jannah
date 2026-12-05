import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../features/struktur/providers/ustadz_providers.dart';
import '../theme/app_theme.dart';

class UstadzScreen extends ConsumerStatefulWidget {
  const UstadzScreen({super.key});

  @override
  ConsumerState<UstadzScreen> createState() => _UstadzScreenState();
}

class _UstadzScreenState extends ConsumerState<UstadzScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ustadzAsync = ref.watch(ustadzListProvider);
    final allUstadz = ustadzAsync.valueOrNull ?? const [];

    final filteredList = allUstadz.where((item) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = item.name.toLowerCase().contains(query) ||
          item.position.toLowerCase().contains(query);
      return matchesSearch;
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
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => smartBack(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dewan Asatidzah & Pengajar',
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
                        '${allUstadz.length} Asatidzah',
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
                    hintText: 'Cari nama atau posisi ustadz...',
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
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List of Ustadz
          Expanded(
            child: ustadzAsync.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.emeraldPrimary,
                    ),
                  )
                : ustadzAsync.hasError
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textSecondary),
                            const SizedBox(height: 12),
                            Text(
                              'Gagal memuat data ustadz.',
                              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => ref.invalidate(ustadzListProvider),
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
                                const Icon(Icons.school_outlined, size: 56, color: AppColors.textSecondary),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada data ustadz.',
                                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              final u = filteredList[index];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: u.photoUrl.isNotEmpty
                                              ? ClipRRect(
                                                  borderRadius: BorderRadius.circular(18),
                                                  child: CachedNetworkImage(
                                                    imageUrl: u.photoUrl,
                                                    fit: BoxFit.cover,
                                                    placeholder: (_, __) => const Center(
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: AppColors.goldLuxury,
                                                      ),
                                                    ),
                                                    errorWidget: (_, __, ___) => const Icon(
                                                      Icons.record_voice_over_rounded,
                                                      color: AppColors.emeraldPrimary,
                                                      size: 28,
                                                    ),
                                                  ),
                                                )
                                              : const Icon(
                                                  Icons.record_voice_over_rounded,
                                                  color: AppColors.emeraldPrimary,
                                                  size: 28,
                                                ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      u.name,
                                                      style: GoogleFonts.poppins(
                                                        fontSize: 15,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.goldLuxury.withValues(alpha: 0.15),
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: Text(
                                                      u.period,
                                                      style: GoogleFonts.inter(
                                                        color: AppColors.goldLuxury,
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  const Icon(Icons.badge_rounded, size: 14, color: AppColors.textSecondary),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      u.position,
                                                      style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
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
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
