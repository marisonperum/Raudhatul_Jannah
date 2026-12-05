// ============================================================================
// EVENT REGISTRATION ENTITY — pendaftaran kehadiran kegiatan (domain layer)
// ============================================================================

class EventRegistration {
  final String id;
  final String eventId;
  final String userId;
  final String userName;
  final DateTime createdAt;

  const EventRegistration({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.userName,
    required this.createdAt,
  });
}
