// ============================================================================
// AGENDA REPOSITORY — kontrak domain layer (CRUD)
// ============================================================================
import '../entities/agenda_entity.dart';

abstract class AgendaRepository {
  /// [includeDrafts] hanya untuk Pengurus/Ketua/Super Admin.
  Future<List<AgendaEvent>> getEvents({
    bool includeDrafts = false,
    String? category,
    int limit = 50,
  });

  Future<AgendaEvent> createEvent({
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    required String createdBy,
    bool asDraft = false,
  });

  Future<void> updateEvent(
    String id, {
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    required String status,
  });

  Future<void> deleteEvent(String id);
}
