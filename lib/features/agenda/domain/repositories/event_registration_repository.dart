// ============================================================================
// EVENT REGISTRATION REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/event_registration_entity.dart';

abstract class EventRegistrationRepository {
  /// Mendaftarkan [userId] ke kegiatan [eventId]. Satu pasangan
  /// (eventId, userId) seharusnya hanya menghasilkan satu pendaftaran.
  Future<EventRegistration> register({
    required String eventId,
    required String userId,
    required String userName,
    List<String> creatorTeams = const [],
  });

  /// Membatalkan pendaftaran (hapus dokumen).
  Future<void> cancel(String registrationId);

  /// Mencari pendaftaran milik [userId] untuk [eventId]; null bila belum ada.
  Future<EventRegistration?> findRegistration({
    required String eventId,
    required String userId,
  });

  /// Semua pendaftaran milik [userId].
  Future<List<EventRegistration>> listByUser(String userId);
}
