// ============================================================================
// DASHBOARD — SECTION 5: KAJIAN TERBARU (data nyata dari kajianListProvider)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../features/agenda/domain/entities/agenda_entity.dart';
import '../../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../../theme/app_theme.dart';

class DashboardKajianSection extends ConsumerWidget {
  const DashboardKajianSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kajianAsync = ref.watch(kajianListProvider);
    final kajianList = kajianAsync.valueOrNull ?? const <AgendaEvent>[];
    final preview = kajianList.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.play_circle_fill_rounded, color: AppColors.emeraldPrimary, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Kajian Terbaru',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.push('/kegiatan'),
              child: Text(
                'Buka Perpustakaan',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: kajianAsync.isLoading && kajianList.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : preview.isEmpty
                    ? Text(
                        'Belum ada kajian terbaru.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < preview.length; i++) ...[
                            if (i > 0) const Divider(height: 20),
                            _KajianItem(event: preview[i]),
                          ],
                        ],
                      ),
          ),
        ),
      ],
    );
  }
}

class _KajianItem extends StatelessWidget {
  const _KajianItem({required this.event});

  final AgendaEvent event;

  @override
  Widget build(BuildContext context) {
    final start = event.startDate.toLocal();

    return InkWell(
      onTap: () => context.push('/kegiatan'),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.menu_book_rounded,
                color: AppColors.emeraldPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(start)} • ${DateFormat('HH:mm').format(start)} WIB',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
