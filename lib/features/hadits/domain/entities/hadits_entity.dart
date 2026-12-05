// ============================================================================
// HADITS ENTITY — domain layer
// ============================================================================

class HaditsItem {
  final String id;
  final String arabic;
  final String translation;
  final String narrator;
  final String createdBy;
  final DateTime createdAt;

  const HaditsItem({
    required this.id,
    required this.arabic,
    required this.translation,
    required this.narrator,
    this.createdBy = '',
    required this.createdAt,
  });
}
