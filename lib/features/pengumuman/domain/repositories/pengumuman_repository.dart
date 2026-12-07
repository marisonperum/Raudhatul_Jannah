// ============================================================================
// PENGUMUMAN REPOSITORY — kontrak domain layer (CRUD via Appwrite)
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
    String communicationType = 'announcement',
    String priorityLevel = 'Normal',
    String targetBlock = 'Semua Blok',
    DateTime? eventDate,
    String eventStartTime = '',
    String eventEndTime = '',
    String eventLocation = '',
    String letterNumber = '',
    String pdfUrl = '',
  });

  Future<void> updateAnnouncement(
    String id, {
    required String title,
    required String content,
    bool isUndangan = false,
    String? targetBlok,
    String communicationType = 'announcement',
    String priorityLevel = 'Normal',
    String targetBlock = 'Semua Blok',
    DateTime? eventDate,
    String eventStartTime = '',
    String eventEndTime = '',
    String eventLocation = '',
    String letterNumber = '',
    String pdfUrl = '',
  });

  Future<void> deleteAnnouncement(String id);
}
