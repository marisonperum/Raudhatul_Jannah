// ============================================================================
// DASHBOARD — SECTION 8: GALERI KEGIATAN TERBARU (data nyata dari
// galleryListProvider, pratinjau maksimal 4 foto)
// ============================================================================
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/galeri/domain/entities/gallery_entity.dart';
import '../../features/galeri/providers/galeri_providers.dart';
import '../../theme/app_theme.dart';
import '../galeri_screen.dart' show urlFotoGaleri;

class DashboardGaleriSection extends ConsumerWidget {
  const DashboardGaleriSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final galeriAsync = ref.watch(galleryListProvider);
    final galeriList = galeriAsync.valueOrNull ?? const <GalleryItem>[];
    final preview = galeriList.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.collections_rounded, color: Colors.purple, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Galeri Kegiatan Terbaru',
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
              onPressed: () => context.push('/galeri'),
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (galeriAsync.isLoading && galeriList.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (preview.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Belum ada foto galeri.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: preview.length,
              itemBuilder: (context, index) {
                final item = preview[index];

                return Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 12),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => context.push('/galeri'),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: urlFotoGaleri(item.imageUrl, width: 160),
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                width: 52,
                                height: 52,
                                color: Colors.purple.withValues(alpha: 0.12),
                                child: const Icon(Icons.photo_rounded,
                                    color: Colors.purple, size: 24),
                              ),
                              placeholder: (_, __) => Container(
                                width: 52,
                                height: 52,
                                color: Colors.purple.withValues(alpha: 0.08),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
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
    );
  }
}
