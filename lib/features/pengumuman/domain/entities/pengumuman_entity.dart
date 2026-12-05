// ============================================================================
// PENGUMUMAN ENTITY — domain layer
// ============================================================================

class PengumumanItem {
  final String id;
  final String title;
  final String content;
  final String attachmentUrl;
  final DateTime publishDate;
  final bool isUndangan;
  final String? targetBlok;

  const PengumumanItem({
    required this.id,
    required this.title,
    required this.content,
    required this.attachmentUrl,
    required this.publishDate,
    this.isUndangan = false,
    this.targetBlok,
  });
}
