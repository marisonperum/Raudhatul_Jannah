// ============================================================================
// DASHBOARD — SECTION 2: AKSES CEPAT HARIAN (6 Quick Action Terpenting)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

class DashboardQuickMenu extends StatelessWidget {
  const DashboardQuickMenu({super.key});

  static const List<(String, IconData, String, Color)> _quickMenus = [
    ('Kegiatan', Icons.calendar_month_rounded, '/kegiatan', AppColors.emeraldPrimary),
    ('Kas & Donasi', Icons.account_balance_wallet_rounded, '/kas-donasi', Colors.amber),
    ('Pengumuman', Icons.campaign_rounded, '/pengumuman', Colors.orange),
    ('Data Jamaah', Icons.groups_rounded, '/jamaah', Colors.teal),
    ('Galeri', Icons.photo_library_rounded, '/galeri', Colors.purple),
    ('Profil Majelis', Icons.mosque_rounded, '/profil', AppColors.emeraldDark),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Akses Cepat Harian',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _quickMenus.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final (label, icon, route, color) = _quickMenus[index];
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: color.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  context.push(route);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
