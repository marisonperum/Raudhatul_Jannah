// ============================================================================
// INVENTORY ITEM ENTITY — domain layer
// ============================================================================
class InventoryItem {
  final String id;
  final String name;
  final String description;
  final int quantity;

  /// Enum Appwrite: baik | perlu_perbaikan | rusak.
  final String condition;
  final String location;
  final DateTime? acquisitionDate;
  final String imageUrl;
  final String createdBy;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.condition,
    required this.location,
    required this.acquisitionDate,
    required this.imageUrl,
    required this.createdBy,
  });

  // --- Kondisi ---------------------------------------------------------------
  static const String conditionBaik = 'baik';
  static const String conditionPerluPerbaikan = 'perlu_perbaikan';
  static const String conditionRusak = 'rusak';

  /// Semua kondisi untuk dropdown form.
  static const List<String> allConditions = [
    conditionBaik,
    conditionPerluPerbaikan,
    conditionRusak,
  ];

  /// Label tampilan Bahasa Indonesia untuk sebuah nilai kondisi.
  static String labelOfCondition(String condition) {
    switch (condition) {
      case conditionBaik:
        return 'Baik';
      case conditionPerluPerbaikan:
        return 'Perlu Perbaikan';
      case conditionRusak:
        return 'Rusak';
      default:
        return condition;
    }
  }

  /// Label kondisi item ini.
  String get conditionLabel => labelOfCondition(condition);
}
