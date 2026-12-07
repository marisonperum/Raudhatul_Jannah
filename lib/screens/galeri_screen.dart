// ============================================================================
// LAYAR GALERI ALBUM DINAMIS — data Appwrite + CRUD Album & Foto
// ============================================================================
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/error/failure.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/galeri/domain/entities/album_entity.dart';
import '../features/galeri/domain/entities/gallery_entity.dart';
import '../features/galeri/pages/album_form_page.dart';
import '../features/galeri/pages/gallery_upload_page.dart';
import '../features/galeri/providers/galeri_providers.dart';
import '../services/cloudinary_service.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

String urlFotoGaleri(String imageUrl, {int width = 600}) {
  if (imageUrl.startsWith('http')) return imageUrl;
  return CloudinaryService.optimizedUrl(imageUrl, width: width);
}

class GaleriScreen extends ConsumerStatefulWidget {
  const GaleriScreen({super.key});

  @override
  ConsumerState<GaleriScreen> createState() => _GaleriScreenState();
}

class _GaleriScreenState extends ConsumerState<GaleriScreen> {
  String _pesanError(Object error) {
    if (error is Failure) return error.message;
    return 'Terjadi kesalahan. Periksa koneksi internet Anda.';
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  Future<void> _hapusAlbum(AlbumItem album) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Album?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'Album "${album.title}" beserta seluruh foto di dalamnya akan dihapus permanen.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(albumRepositoryProvider).deleteAlbum(album.id);
      ref.invalidate(albumsListProvider);
      _showSnackBar('Album berhasil dihapus.', isError: false);
    } catch (error) {
      _showSnackBar(_pesanError(error), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final bisaKelola = canManageGallery(user);
    final albumsAsync = ref.watch(albumsListProvider);

    return Scaffold(
      body: Column(
        children: [
          // Seamless Emerald-Gold Gradient Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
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
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                      onPressed: () => smartBack(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Album Galeri Majelis',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (bisaKelola)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.goldLuxury,
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          final created = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AlbumFormPage()),
                          );
                          if (created == true) {
                            ref.invalidate(albumsListProvider);
                          }
                        },
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: Text(
                          'Buat Album',
                          style: GoogleFonts.poppins(
                              fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Jelajahi album kegiatan atau buat album baru.',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Albums Grid
          Expanded(
            child: albumsAsync.when(
              data: (albums) {
                if (albums.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.photo_album_outlined,
                            size: 64, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada album galeri.',
                          style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        if (bisaKelola) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Ketuk tombol "Buat Album" di atas untuk mulai.',
                            style: GoogleFonts.inter(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                final screenWidth = MediaQuery.of(context).size.width;
                final albumCols =
                    screenWidth > 600 ? 4 : (screenWidth < 360 ? 2 : 2);
                final albumAspect = screenWidth < 360
                    ? 0.78
                    : (screenWidth > 600 ? 0.95 : 0.82);

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(albumsListProvider),
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: albumCols,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: albumAspect,
                    ),
                    itemCount: albums.length,
                    itemBuilder: (context, index) {
                      final album = albums[index];
                      return _AlbumCard(
                        album: album,
                        bisaKelola: bisaKelola,
                        onEdit: () async {
                          final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlbumFormPage(album: album),
                            ),
                          );
                          if (updated == true) {
                            ref.invalidate(albumsListProvider);
                          }
                        },
                        onDelete: () => _hapusAlbum(album),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlbumDetailScreen(album: album),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(
                child:
                    CircularProgressIndicator(color: AppColors.emeraldPrimary),
              ),
              error: (err, _) => Center(
                child: Text(
                  _pesanError(err),
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  final AlbumItem album;
  final bool bisaKelola;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _AlbumCard({
    required this.album,
    required this.bisaKelola,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: AppColors.emeraldPrimary.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (album.coverUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: urlFotoGaleri(album.coverUrl, width: 600),
                fit: BoxFit.cover,
                placeholder: (_, __) => const Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.emeraldPrimary),
                ),
                errorWidget: (_, __, ___) => _fallbackCover(),
              )
            else
              _fallbackCover(),
            Positioned(
              top: 8,
              right: 8,
              child: bisaKelola
                  ? PopupMenuButton<String>(
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.more_vert_rounded,
                            color: Colors.white, size: 18),
                      ),
                      onSelected: (val) {
                        if (val == 'edit') onEdit();
                        if (val == 'delete') onDelete();
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit Album')),
                        PopupMenuItem(
                            value: 'delete',
                            child: Text('Hapus',
                                style: TextStyle(color: AppColors.danger))),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 24, 14, 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      album.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (album.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        album.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 11,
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
    );
  }

  Widget _fallbackCover() {
    return Container(
      color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
      child: const Center(
        child: Icon(
          Icons.photo_album_rounded,
          size: 48,
          color: AppColors.emeraldPrimary,
        ),
      ),
    );
  }
}

// ============================================================================
// ALBUM DETAIL SCREEN — Menampilkan & Mengelola Foto dalam Album
// ============================================================================
class AlbumDetailScreen extends ConsumerWidget {
  const AlbumDetailScreen({super.key, required this.album});

  final AlbumItem album;

  void _bukaViewer(BuildContext context, WidgetRef ref, GalleryItem item) {
    final user = ref.read(authStateProvider).valueOrNull;
    final bisaHapus = canDeleteGallery(user);
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              album.title,
                              style: GoogleFonts.inter(
                                color: AppColors.goldSoft,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (bisaHapus)
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: AppColors.danger),
                          tooltip: 'Hapus foto',
                          onPressed: () => _konfirmasiHapusFoto(
                              context, ref, item, dialogContext),
                        ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white),
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: InteractiveViewer(
                        child: CachedNetworkImage(
                          imageUrl: urlFotoGaleri(item.imageUrl, width: 1200),
                          fit: BoxFit.contain,
                          placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.goldLuxury,
                            ),
                          ),
                          errorWidget: (_, __, ___) => const Center(
                            child: Icon(
                              Icons.broken_image_rounded,
                              size: 56,
                              color: Colors.white38,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (item.uploadedBy.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Diunggah oleh ${item.uploadedBy}',
                      style: GoogleFonts.inter(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _konfirmasiHapusFoto(BuildContext context, WidgetRef ref,
      GalleryItem item, BuildContext dialogContext) async {
    final messenger = ScaffoldMessenger.of(context);
    final navDialog = Navigator.of(dialogContext);
    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Foto?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'Foto "${item.title}" akan dihapus permanen dari album.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    navDialog.pop();
    try {
      await ref.read(galleryRepositoryProvider).deleteGalleryItem(item.id);
      ref.invalidate(galleryByAlbumProvider(album.id));
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Foto berhasil dihapus.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error.toString(), style: GoogleFonts.inter()),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final bisaKelola = canManageGallery(user);
    final photosAsync = ref.watch(galleryByAlbumProvider(album.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          album.title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (bisaKelola)
            IconButton(
              tooltip: 'Unggah Foto ke Album Ini',
              onPressed: () async {
                final uploaded = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GalleryUploadPage(albumId: album.id),
                  ),
                );
                if (uploaded == true) {
                  ref.invalidate(galleryByAlbumProvider(album.id));
                }
              },
              icon: const Icon(Icons.add_a_photo_rounded),
            ),
        ],
      ),
      body: photosAsync.when(
        data: (photos) {
          if (photos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_library_outlined,
                      size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada foto dalam album ini.',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  if (bisaKelola) ...[
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                GalleryUploadPage(albumId: album.id),
                          ),
                        );
                        ref.invalidate(galleryByAlbumProvider(album.id));
                      },
                      icon: const Icon(Icons.add_a_photo_rounded),
                      label: Text('Unggah Foto Pertama',
                          style:
                              GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ],
              ),
            );
          }
          final screenWidth = MediaQuery.of(context).size.width;
          final photoCols = screenWidth > 600 ? 4 : (screenWidth < 360 ? 2 : 2);

          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(galleryByAlbumProvider(album.id)),
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: photoCols,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.88,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final item = photos[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _bukaViewer(context, ref, item),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: urlFotoGaleri(item.imageUrl),
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (_, __, ___) => const Center(
                            child: Icon(Icons.broken_image_rounded,
                                size: 40, color: AppColors.textSecondary),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.75),
                                ],
                              ),
                            ),
                            child: Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
        ),
        error: (err, _) => Center(
          child: Text(
            'Gagal memuat foto: $err',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
