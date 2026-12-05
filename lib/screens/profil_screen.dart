import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart';
import '../features/profil_majelis/pages/majelis_profile_form_page.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/majelis_logo_widget.dart';

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(majelisProfileProvider);
    final profile = profileAsync.valueOrNull;
    final user = ref.watch(authStateProvider).valueOrNull;
    final canEdit = user != null &&
        (user.role == UserRole.ketua || user.role == UserRole.superAdmin);

    return Scaffold(
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(majelisProfileProvider),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Seamless Emerald-Gold Gradient Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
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
                            'Profil Majelis Ta\'lim',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings_rounded, color: Colors.white),
                          tooltip: 'Pengaturan & Akun',
                          onPressed: () => context.push('/pengaturan'),
                        ),
                        if (canEdit)
                          IconButton(
                            icon: const Icon(Icons.edit_rounded, color: Colors.white),
                            tooltip: 'Edit Profil Majelis',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MajelisProfileFormPage(profile: profile),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const MajelisLogoWidget(
                      size: 90,
                      backgroundColor: Colors.white,
                      borderColor: AppColors.goldLuxury,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile?.title.isNotEmpty == true
                          ? profile!.title
                          : "Majelis Ta'lim Raudhatul Jannah",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kasihan, Bantul, D.I. Yogyakarta',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: AppColors.goldSoft,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.mosque_rounded, color: AppColors.emeraldPrimary, size: 22),
                                const SizedBox(width: 10),
                                Text(
                                  'Visi & Misi Majelis',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              profile?.description.isNotEmpty == true
                                  ? profile!.description
                                  : 'Profil majelis sedang dimuat...',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                height: 1.6,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded, color: AppColors.goldLuxury, size: 22),
                                const SizedBox(width: 10),
                                Text(
                                  'Alamat Sekretariat',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              profile?.address.isNotEmpty == true
                                  ? profile!.address
                                  : 'Alamat sedang dimuat...',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.emeraldPrimary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () async {
                                  final link = profile?.mapLink ?? '';
                                  final uri = Uri.tryParse(link);
                                  if (uri == null || link.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Lokasi peta belum diatur oleh pengurus.',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  if (!await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  )) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Tidak dapat membuka peta.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.map_rounded, size: 18),
                                label: Text(
                                  'Buka Peta Lokasi',
                                  style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14),
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}
