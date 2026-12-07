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
            child: Material(
              color: Colors.transparent,
              child: SwitchListTile(
                title: const Text('Mode Tampilan Gelap (Dark Mode)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Ganti tema warna aplikasi'),
                value: isDark,
                activeColor: AppColors.emeraldPrimary,
                onChanged: (val) {
                  ref.read(themeModeProvider.notifier).state = val ? ThemeMode.dark : ThemeMode.light;
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Material(
              color: Colors.transparent,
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
          ),
          const SizedBox(height: 12),
          Card(
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                leading: const Icon(Icons.lock_reset_rounded, color: AppColors.emeraldPrimary),
                title: const Text('Ubah Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Perbarui kata sandi akun Anda'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showChangePasswordDialog(context, ref),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Material(
              color: Colors.transparent,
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
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    var obscureOld = true;
    var obscureNew = true;
    var obscureConfirm = true;
    var isSaving = false;

    try {
      final updated = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Ubah Kata Sandi'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: oldController,
                      obscureText: obscureOld,
                      enabled: !isSaving,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi Lama',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureOld
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setDialogState(() => obscureOld = !obscureOld),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi lama wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: newController,
                      obscureText: obscureNew,
                      enabled: !isSaving,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi Baru',
                        prefixIcon: const Icon(Icons.lock_reset_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureNew
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setDialogState(() => obscureNew = !obscureNew),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi baru wajib diisi.';
                        }
                        if (v.length < 8) {
                          return 'Kata sandi baru minimal 8 karakter.';
                        }
                        if (v == oldController.text) {
                          return 'Kata sandi baru harus berbeda dari yang lama.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: confirmController,
                      obscureText: obscureConfirm,
                      enabled: !isSaving,
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Kata Sandi Baru',
                        prefixIcon: const Icon(Icons.check_circle_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureConfirm
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setDialogState(
                              () => obscureConfirm = !obscureConfirm),
                        ),
                      ),
                      validator: (v) {
                        if (v != newController.text) {
                          return 'Konfirmasi kata sandi tidak cocok.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed:
                    isSaving ? null : () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() => isSaving = true);
                        try {
                          await ref
                              .read(authStateProvider.notifier)
                              .updatePassword(
                                oldPassword: oldController.text,
                                newPassword: newController.text,
                              );
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        } catch (error) {
                          setDialogState(() => isSaving = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AuthController.errorMessage(error),
                                ),
                                backgroundColor: AppColors.danger,
                              ),
                            );
                          }
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      );
      if (updated == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kata sandi berhasil diperbarui.'),
          ),
        );
      }
    } finally {
      oldController.dispose();
      newController.dispose();
      confirmController.dispose();
    }
  }
}
