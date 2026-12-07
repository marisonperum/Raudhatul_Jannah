// ============================================================================
// HADITS FORM PAGE — Form Tambah Hadits Baru
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/nav_helper.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/hadits_providers.dart';

class HaditsFormPage extends ConsumerStatefulWidget {
  const HaditsFormPage({super.key});

  @override
  ConsumerState<HaditsFormPage> createState() => _HaditsFormPageState();
}

class _HaditsFormPageState extends ConsumerState<HaditsFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _arabicController = TextEditingController();
  final _translationController = TextEditingController();
  final _narratorController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _arabicController.dispose();
    _translationController.dispose();
    _narratorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final user = ref.read(authStateProvider).valueOrNull;
      final createdBy = user?.name ?? 'Pengurus';

      await ref.read(haditsRepositoryProvider).createHadits(
            arabic: _arabicController.text,
            translation: _translationController.text,
            narrator: _narratorController.text,
            createdBy: createdBy,
          );

      ref.invalidate(haditsListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.goldLuxury),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hadits baru berhasil ditambahkan ke pustaka!',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.emeraldDark,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
        smartBack(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan hadits: $e',
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Hadits Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => smartBack(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Teks Arab Hadits',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _arabicController,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.amiri(fontSize: 18, height: 1.6),
                decoration: InputDecoration(
                  hintText: 'اكتب النص العربي هنا...',
                  hintStyle: GoogleFonts.amiri(fontSize: 16),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Teks Arab tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Text(
                'Terjemahan Bahasa Indonesia',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _translationController,
                maxLines: 4,
                style: theme.textTheme.bodyMedium,
                decoration: const InputDecoration(
                  hintText: 'Masukkan arti / terjemahan hadits...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Terjemahan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Text(
                'Perawi / Sumber Hadits',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _narratorController,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Contoh: HR. Bukhari No. 1234 atau HR. Muslim',
                  prefixIcon: Icon(
                    Icons.bookmark_outline_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Perawi/sumber tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isLoading ? 'Menyimpan...' : 'Simpan ke Pustaka',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
