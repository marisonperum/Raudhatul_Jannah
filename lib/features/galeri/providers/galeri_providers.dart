// ============================================================================
// PROVIDERS — galeri & album
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../agenda/providers/agenda_providers.dart'
    show canDeleteContent, canManageContent;
import '../../auth/domain/entities/user_entity.dart';
import '../data/repositories/album_repository_impl.dart';
import '../data/repositories/gallery_repository_impl.dart';
import '../domain/entities/album_entity.dart';
import '../domain/entities/gallery_entity.dart';
import '../domain/repositories/album_repository.dart';
import '../domain/repositories/gallery_repository.dart';

final albumRepositoryProvider = Provider<AlbumRepository>((ref) {
  return AlbumRepositoryImpl();
});

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  return GalleryRepositoryImpl();
});

final albumsListProvider = FutureProvider.autoDispose<List<AlbumItem>>((ref) {
  return ref.watch(albumRepositoryProvider).getAlbums();
});

final galleryByAlbumProvider = FutureProvider.autoDispose.family<List<GalleryItem>, String>((ref, albumId) {
  return ref.watch(galleryRepositoryProvider).getGalleryByAlbum(albumId);
});

final galleryListProvider = FutureProvider.autoDispose<List<GalleryItem>>((ref) async {
  final albums = await ref.watch(albumsListProvider.future);
  final allPhotos = <GalleryItem>[];
  for (final album in albums) {
    try {
      final photos = await ref.watch(galleryByAlbumProvider(album.id).future);
      allPhotos.addAll(photos);
    } catch (_) {}
  }
  return allPhotos;
});

/// Kelola galeri (unggah, buat/edit/hapus album): Pengurus/Ketua/Super Admin.
bool canManageGallery(UserEntity? user) => canManageContent(user);

/// Hapus foto/album: Ketua/Super Admin.
bool canDeleteGallery(UserEntity? user) => canDeleteContent(user);
