// ============================================================================
// PENGUMUMAN REPOSITORY — kontrak domain layer (CRUD)
// ============================================================================
import '../entities/pengumuman_entity.dart';

abstract class PengumumanRepository {
  Future<List<PengumumanItem>> getAnnouncements({int limit = 50});

  Future<PengumumanItem> createAnnouncement({
    required String title,
    required String content,
    required String createdBy,
    bool isUndangan = false,
    String? targetBlok,
  });

  Future<void> updateAnnouncement(
    String id, {
    required String title,
    required String content,
    bool isUndangan = false,
    String? targetBlok,
  });

  Future<void> deleteAnnouncement(String id);
}
