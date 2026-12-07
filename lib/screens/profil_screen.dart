// ============================================================================
// PROFIL SCREEN — Profil Majelis Ta'lim & Profil Saya (Akun Pengguna)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/error/failure.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart';
import '../features/profil_majelis/pages/majelis_profile_form_page.dart';
import '../services/github_update_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/majelis_logo_widget.dart';
import '../widgets/nav_helper.dart';

/// 1. PROFIL MAJELIS TA'LIM (Organisasi) — Diakses via Bottom Nav Bar "Profil" (/profil)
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
          padding: const EdgeInsets.only(bottom: 28),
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
                          icon: const Icon(Icons.system_update_rounded, color: AppColors.goldSoft),
                          tooltip: 'Cek Pembaruan Aplikasi',
                          onPressed: () => GithubUpdateService.checkForUpdates(context, manualCheck: true),
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_outline_rounded, color: Colors.white),
                          tooltip: 'Profil Saya',
                          onPressed: () => context.push('/profil-saya'),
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
                      profile?.address.isNotEmpty == true
                          ? profile!.address
                          : 'Kasihan, Bantul, D.I. Yogyakarta',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        color: AppColors.goldSoft,
                        fontSize: 12.5,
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
                    const SizedBox(height: 16),
                    // QR Code Download Aplikasi Terbaru (GitHub Release)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.qr_code_2_rounded, color: AppColors.goldLuxury, size: 22),
                                const SizedBox(width: 10),
                                Text(
                                  'Download Aplikasi Terbaru',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Pindai QR Code di bawah menggunakan kamera ponsel atau ketuk tombol untuk mengunduh update aplikasi versi terbaru langsung dari GitHub resmi.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  'https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=${Uri.encodeComponent('https://github.com/marisonperum/Raudhatul_Jannah/releases/latest/download/app-release.apk')}',
                                  width: 140,
                                  height: 140,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return SizedBox(
                                      width: 140,
                                      height: 140,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.emeraldPrimary,
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                                  errorBuilder: (_, __, ___) => const SizedBox(
                                    width: 140,
                                    height: 140,
                                    child: Center(
                                      child: Icon(Icons.qr_code_rounded, size: 64, color: AppColors.emeraldPrimary),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.goldLuxury,
                                  foregroundColor: Colors.black87,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () async {
                                  final uri = Uri.parse('https://github.com/marisonperum/Raudhatul_Jannah/releases/latest/download/app-release.apk');
                                  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Tidak dapat membuka unduhan APK.')),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.download_rounded, size: 18),
                                label: Text(
                                  '📥 Download APK Terbaru (GitHub)',
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FutureBuilder<Map<String, String>>(
                      future: GithubUpdateService.fetchVersionInfo(),
                      builder: (context, snapshot) {
                        final current = snapshot.data?['current'] ?? '1.0.6';
                        final latest = snapshot.data?['latest'] ?? current;
                        final hasNewer = latest != current;

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.system_update_rounded, color: AppColors.emeraldPrimary, size: 22),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Cek Pembaruan Aplikasi',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                      decoration: BoxDecoration(
                                        color: hasNewer
                                            ? Colors.orange.withValues(alpha: 0.15)
                                            : AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: hasNewer
                                              ? Colors.orange.shade800.withValues(alpha: 0.4)
                                              : AppColors.emeraldPrimary.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        hasNewer ? 'v$latest Tersedia!' : 'Versi Terkini',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: hasNewer ? Colors.orange.shade800 : AppColors.emeraldPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  hasNewer
                                      ? 'Aplikasi Anda saat ini v$current. Pembaruan v$latest telah rilis di GitHub. Ketuk tombol untuk memperbarui secara otomatis.'
                                      : 'Versi Terpasang: v$current (Sesuai rilis v$latest terbaru di GitHub). Aplikasi Anda berada pada versi terkini.',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  height: 46,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: hasNewer ? AppColors.goldLuxury : AppColors.emeraldPrimary,
                                      foregroundColor: hasNewer ? Colors.black87 : Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: () {
                                      GithubUpdateService.checkForUpdates(context, manualCheck: true);
                                    },
                                    icon: const Icon(Icons.refresh_rounded, size: 18),
                                    label: Text(
                                      hasNewer ? '🚀 Perbarui ke v$latest Sekarang' : 'Cek Pembaruan Versi Baru',
                                      style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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

/// 2. PROFIL SAYA (Akun Pengguna) — Diakses via Edit Header / Menu (/profil-saya)
class ProfilSayaScreen extends ConsumerStatefulWidget {
  const ProfilSayaScreen({super.key});

  @override
  ConsumerState<ProfilSayaScreen> createState() => _ProfilSayaScreenState();
}

class _ProfilSayaScreenState extends ConsumerState<ProfilSayaScreen> {
  void _showEditProfileDialog(UserEntity user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final addressController = TextEditingController(text: user.address);
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

          return Container(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 28 + bottomPadding),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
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
                      const Icon(Icons.edit_note_rounded, color: AppColors.emeraldPrimary, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Edit Profil Saya',
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.emeraldPrimary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Nomor Telepon / WhatsApp',
                      prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.emeraldPrimary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Alamat Domisili',
                      prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.emeraldPrimary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                await ref.read(authStateProvider.notifier).updateProfile(
                                      name: nameController.text.trim(),
                                      phone: phoneController.text.trim(),
                                      address: addressController.text.trim(),
                                    );
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profil berhasil diperbarui!'),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              } catch (e) {
                                setModalState(() => saving = false);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Gagal memperbarui profil: $e'),
                                    backgroundColor: AppColors.danger,
                                  ),
                                );
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text('Simpan Perubahan', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

          return Container(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 28 + bottomPadding),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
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
                      const Icon(Icons.lock_reset_rounded, color: AppColors.goldLuxury, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Ubah Kata Sandi',
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: oldPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Lama',
                      prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.goldLuxury),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: newPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Baru (Min. 8 karakter)',
                      prefixIcon: const Icon(Icons.lock_clock_outlined, color: AppColors.goldLuxury),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Konfirmasi Kata Sandi Baru',
                      prefixIcon: const Icon(Icons.check_circle_outline_rounded, color: AppColors.goldLuxury),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              final oldPwd = oldPasswordController.text;
                              final newPwd = newPasswordController.text;
                              final confirmPwd = confirmPasswordController.text;

                              if (oldPwd.isEmpty || newPwd.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Kata sandi lama dan baru wajib diisi.')),
                                );
                                return;
                              }
                              if (newPwd.length < 8) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Kata sandi baru minimal 8 karakter.')),
                                );
                                return;
                              }
                              if (newPwd != confirmPwd) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Konfirmasi kata sandi baru tidak cocok.')),
                                );
                                return;
                              }

                              setModalState(() => saving = true);
                              try {
                                await ref.read(authStateProvider.notifier).updatePassword(
                                      oldPassword: oldPwd,
                                      newPassword: newPwd,
                                    );
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Kata sandi berhasil diubah!'),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              } on Failure catch (e) {
                                setModalState(() => saving = false);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.message),
                                    backgroundColor: AppColors.danger,
                                  ),
                                );
                              } catch (_) {
                                setModalState(() => saving = false);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Gagal mengubah kata sandi. Coba lagi.'),
                                    backgroundColor: AppColors.danger,
                                  ),
                                );
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text('Simpan Kata Sandi Baru', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;

    final statusColor = user?.status == UserStatus.aktif
        ? AppColors.success
        : (user?.status == UserStatus.pending ? AppColors.warning : AppColors.textSecondary);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(authStateProvider.notifier).refreshProfile();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Emerald-Gold Gradient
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
                            'Profil Saya & Akun',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // KARTU PROFIL SAYA
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(
                          color: AppColors.goldLuxury.withValues(alpha: 0.4),
                          width: 1.2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [AppColors.goldLuxury, AppColors.goldSoft],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.goldLuxury.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 30,
                                    backgroundColor: AppColors.emeraldDark,
                                    child: Text(
                                      (user?.name.trim().isNotEmpty == true)
                                          ? user!.name.trim()[0].toUpperCase()
                                          : 'U',
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.goldLuxury,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user?.name ?? 'Pengguna Majelis',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        user?.email ?? '-',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                            decoration: BoxDecoration(
                                              color: AppColors.goldLuxury.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.6)),
                                            ),
                                            child: Text(
                                              user?.displayRole.toUpperCase() ?? 'JAMAAH',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.goldLuxury,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: statusColor.withValues(alpha: 0.6)),
                                            ),
                                            child: Text(
                                              user?.status == UserStatus.aktif ? 'AKTIF' : 'PENDING',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: statusColor,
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
                            const Divider(height: 32),

                            _profileRow(Icons.phone_outlined, 'Nomor Telepon / WhatsApp', user?.phone.isNotEmpty == true ? user!.phone : '-'),
                            const SizedBox(height: 14),
                            _profileRow(Icons.location_on_outlined, 'Alamat Domisili', user?.address.isNotEmpty == true ? user!.address : '-'),
                            const SizedBox(height: 14),
                            _profileRow(Icons.badge_outlined, 'Peran & Jabatan', user?.displayRole ?? 'Jamaah Majelis'),
                            const SizedBox(height: 22),

                            // Tombol Edit Profil & Ubah Password
                            if (user != null) ...[
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.emeraldPrimary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                  onPressed: () => _showEditProfileDialog(user),
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  label: Text('Edit Profil Saya', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.goldLuxury,
                                    side: const BorderSide(color: AppColors.goldLuxury, width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  onPressed: () => _showChangePasswordDialog(),
                                  icon: const Icon(Icons.lock_reset_rounded, size: 18),
                                  label: Text('Ubah Kata Sandi', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                ),
                              ),
                            ],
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

  Widget _profileRow(IconData icon, String label, String value) {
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
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
