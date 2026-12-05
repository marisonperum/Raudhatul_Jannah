import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentStep = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'badge': 'Halaman 1 • Komunitas Muslim',
      'title': 'Jamaah Terhubung',
      'desc': 'Jalin ukhuwah islamiyah hangat antar-ibu jamaah, pengurus, dan dewan asatidzah dalam satu platform komunitas beradab.',
      'icon': Icons.groups_3_rounded,
    },
    {
      'badge': 'Halaman 2 • Majelis Ta\'lim Modern',
      'title': 'Kelola Kegiatan',
      'desc': 'Pantau kalender pengajian rutin, santunan, peringatan hari besar Islam, lokasi peta, hingga dokumentasi acara dengan rapi.',
      'icon': Icons.event_available_rounded,
    },
    {
      'badge': 'Halaman 3 • Amanah & Terbuka',
      'title': 'Transparansi Keuangan',
      'desc': 'Lihat saldo kas, pemasukan, pengeluaran, progres donasi jariyah, dan laporan bulanan yang jelas dan terpercaya.',
      'icon': Icons.account_balance_wallet_rounded,
    },
    {
      'badge': 'Halaman 4 • Ilmu Sepanjang Hayat',
      'title': 'Belajar Bersama',
      'desc': 'Akses video kajian, rekaman audio MP3, serta modul PDF materi pilihan yang dapat disimpan dan dibaca kapan saja.',
      'icon': Icons.auto_stories_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentStep];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.goldLuxury.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      slide['badge'] as String,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.emeraldPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Lewati'),
                  ),
                ],
              ),
              Column(
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.emeraldDark, AppColors.emeraldPrimary],
                      ),
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.emeraldPrimary.withValues(alpha: 0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      slide['icon'] as IconData,
                      size: 68,
                      color: AppColors.goldSoft,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    slide['title'] as String,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    slide['desc'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: index == _currentStep ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: index == _currentStep ? AppColors.goldLuxury : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () => setState(() => _currentStep--),
                        child: const Text('Kembali'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () {
                        if (_currentStep < _slides.length - 1) {
                          setState(() => _currentStep++);
                        } else {
                          context.go('/login');
                        }
                      },
                      child: Text(
                        _currentStep < _slides.length - 1 ? 'Lanjut' : 'Masuk Aplikasi',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
