// ============================================================================
// INVENTORY REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/inventory_entity.dart';

abstract class InventoryRepository {
  /// Daftar seluruh inventaris (urut nama A-Z, pagination offset otomatis).
  Future<List<InventoryItem>> getItems();

  Future<InventoryItem> createItem({
    required String name,
    required String description,
    required int quantity,
    required String condition,
    required String location,
    DateTime? acquisitionDate,
    required String createdBy,
  });

  Future<void> updateItem(
    String id, {
    required String name,
    required String description,
    required int quantity,
    required String condition,
    required String location,
    DateTime? acquisitionDate,
  });

  Future<void> deleteItem(String id);
}
