// ============================================================================
// DATA SOURCE APPWRITE — profil majelis, struktur, dan ringkasan beranda
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../services/appwrite_service.dart';

class ContentRemoteDataSource {
  final TablesDB _tables;

  ContentRemoteDataSource({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  Future<models.RowList> listRows(
    String tableId, {
    List<String>? queries,
  }) {
    return _tables.listRows(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: tableId,
      queries: queries,
    );
  }

  Future<models.Row?> getFirstRow(String tableId) async {
    final result = await listRows(tableId, queries: [Query.limit(1)]);
    if (result.total == 0) return null;
    return result.rows.first;
  }

  Future<void> updateRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  }) async {
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: tableId,
      rowId: rowId,
      data: data,
    );
  }

  Future<models.Row> createRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  }) {
    return _tables.createRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: tableId,
      rowId: rowId,
      data: data,
    );
  }

  Future<void> deleteRow({
    required String tableId,
    required String rowId,
  }) async {
    await _tables.deleteRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: tableId,
      rowId: rowId,
    );
  }
}
