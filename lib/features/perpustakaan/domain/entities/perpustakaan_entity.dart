// ============================================================================
// PERPUSTAKAAN DIGITAL ENTITY — Data Model Kitab PDF
// ============================================================================

class PdfBookEntity {
  final String id;
  final String title;
  final String arabicTitle;
  final String category; // maulid | yasin_tahlil | istighosah | buku_kajian | lainnya
  final String description;
  final String assetPath; // Local asset path (fallback)
  final String fileId; // Appwrite Storage File ID
  final String fileUrl; // Appwrite Storage / Remote Download URL
  final int fileSize;
  final String createdBy;
  final DateTime createdAt;
  final bool isHidden;

  const PdfBookEntity({
    required this.id,
    required this.title,
    this.arabicTitle = '',
    this.category = 'lainnya',
    this.description = '',
    this.assetPath = '',
    this.fileId = '',
    this.fileUrl = '',
    this.fileSize = 0,
    this.createdBy = '',
    required this.createdAt,
    this.isHidden = false,
  });

  bool get isLocal => assetPath.isNotEmpty;

  static String categoryLabel(String category) {
    switch (category) {
      case 'maulid':
        return 'Maulid';
      case 'yasin_tahlil':
        return 'Yasin & Tahlil';
      case 'istighosah':
        return 'Istighosah';
      case 'buku_kajian':
        return 'Buku Kajian';
      default:
        return 'Umum';
    }
  }
}
