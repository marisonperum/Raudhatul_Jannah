// ============================================================================
// PENGUMUMAN ENTITY — domain layer (Single Source of Truth from Appwrite)
// ============================================================================

class PengumumanItem {
  final String id;
  final String title;
  final String content;
  final String attachmentUrl;
  final DateTime publishDate;
  final bool isUndangan;
  final String? targetBlok;
  final String communicationType; // announcement | official_invitation
  final String priorityLevel; // Normal | Penting | Mendesak
  final String targetBlock;
  final DateTime? eventDate;
  final String eventStartTime;
  final String eventEndTime;
  final String eventLocation;
  final String letterNumber;
  final String pdfUrl;
  final String createdBy;

  const PengumumanItem({
    required this.id,
    required this.title,
    required this.content,
    required this.attachmentUrl,
    required this.publishDate,
    this.isUndangan = false,
    this.targetBlok = 'Semua Blok',
    this.communicationType = 'announcement',
    this.priorityLevel = 'Normal',
    this.targetBlock = 'Semua Blok',
    this.eventDate,
    this.eventStartTime = '',
    this.eventEndTime = '',
    this.eventLocation = '',
    this.letterNumber = '',
    this.pdfUrl = '',
    this.createdBy = '',
  });

  /// Getter alias untuk kompatibilitas priority
  String get priority => priorityLevel;
}
