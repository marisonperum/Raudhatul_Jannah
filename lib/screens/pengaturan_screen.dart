import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/providers/auth_providers.dart';
import '../services/github_update_service.dart';
import '../main.dart';
import '../theme/app_theme.dart';

class PengaturanScreen extends ConsumerWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan & Akun'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => smartBack(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Mode Tampilan Gelap (Dark Mode)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Ganti tema warna aplikasi'),
              value: isDark,
              activeThumbColor: AppColors.emeraldPrimary,
              onChanged: (val) {
                ref.read(themeModeProvider.notifier).state = val ? ThemeMode.dark : ThemeMode.light;
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.system_update_rounded, color: AppColors.goldLuxury),
              title: const Text('Cek Pembaruan Aplikasi', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Periksa versi terbaru dari GitHub Releases'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                GithubUpdateService.checkForUpdates(context, manualCheck: true);
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_reset_rounded, color: AppColors.emeraldPrimary),
              title: const Text('Ubah Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Formulir ubah kata sandi')),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
              title: const Text('Keluar dari Akun', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.danger)),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Keluar dari Akun?'),
                    content: const Text(
                      'Anda perlu login kembali untuk mengakses aplikasi.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text(
                          'Keluar',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                await ref.read(authStateProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}
