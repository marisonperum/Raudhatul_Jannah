// ============================================================================
// AGENDA EVENT ENTITY — domain layer
// ============================================================================

/// Kategori agenda sesuai koleksi `events`.
class AgendaCategory {
  static const values = [
    'kajian',
    'rapat',
    'bakti_sosial',
    'santunan',
    'qurban',
    'lainnya',
  ];

  static String labelOf(String value) {
    switch (value) {
      case 'kajian':
        return 'Kajian';
      case 'rapat':
        return 'Rapat';
      case 'bakti_sosial':
        return 'Bakti Sosial';
      case 'santunan':
        return 'Santunan';
      case 'qurban':
        return 'Qurban';
      default:
        return 'Lainnya';
    }
  }
}

class AgendaEvent {
  final String id;
  final String title;
  final String description;
  final String category;
  final String bannerUrl;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final DateTime createdAt;

  const AgendaEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.bannerUrl,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
  });

  bool get isPublished => status == 'published';
  bool get isUpcoming =>
      DateTime.now().toUtc().isBefore(endDate.toUtc());
}
