// ============================================================================
// DASHBOARD — SECTION: AKSES CEPAT HARIAN (Modern Dashboard Quick Menu)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

class DashboardQuickMenu extends StatelessWidget {
  const DashboardQuickMenu({super.key});

  static const List<(String, IconData, String, Color)> _quickMenus = [
    ('Kegiatan', Icons.calendar_month_rounded, '/kegiatan', AppColors.emeraldPrimary),
    ('Al-Qur\'an', Icons.menu_book_rounded, '/quran', AppColors.goldLuxury),
    ('Perpustakaan', Icons.auto_stories_rounded, '/perpustakaan', AppColors.emeraldDark),
    ('Kas & Donasi', Icons.account_balance_wallet_rounded, '/kas-donasi', Colors.amber),
    ('Pengumuman', Icons.campaign_rounded, '/pengumuman', Colors.orange),
    ('Musyawarah', Icons.how_to_vote_rounded, '/polling', Colors.teal),
    ('Data Jamaah', Icons.groups_rounded, '/jamaah', Colors.indigo),
    ('Galeri', Icons.photo_library_rounded, '/galeri', Colors.purple),
    ('Struktur Org.', Icons.account_tree_rounded, '/struktur', Colors.blueGrey),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Split into rows of 3 items
    final row1 = _quickMenus.sublist(0, 3);
    final row2 = _quickMenus.sublist(3, 6);
    final row3 = _quickMenus.sublist(6, _quickMenus.length);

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
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildMenuRow(context, row1, isDark),
        const SizedBox(height: 10),
        _buildMenuRow(context, row2, isDark),
        if (row3.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildMenuRow(context, row3, isDark),
        ],
      ],
    );
  }

  Widget _buildMenuRow(
      BuildContext context, List<(String, IconData, String, Color)> items, bool isDark) {
    return Row(
      children: items.map((item) {
        final (label, icon, route, color) = item;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: items.last == item && items.length < 3 ? 0 : 8,
              left: items.first == item ? 0 : 8,
            ),
            child: _QuickMenuCard(
              label: label,
              icon: icon,
              route: route,
              color: color,
              isDark: isDark,
            ),
          ),
        );
      }).toList()..addAll(
        List.generate(
          3 - items.length,
          (_) => const Expanded(child: SizedBox.shrink()),
        ),
      ),
    );
  }
}

class _QuickMenuCard extends StatefulWidget {
  final String label;
  final IconData icon;
  final String route;
  final Color color;
  final bool isDark;

  const _QuickMenuCard({
    required this.label,
    required this.icon,
    required this.route,
    required this.color,
    required this.isDark,
  });

  @override
  State<_QuickMenuCard> createState() => _QuickMenuCardState();
}

class _QuickMenuCardState extends State<_QuickMenuCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final cardBg = widget.isDark ? AppColors.darkCard : AppColors.lightCard;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        context.push(widget.route);
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: widget.isDark ? 0.12 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  color: widget.color,
                  size: 22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: widget.isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
