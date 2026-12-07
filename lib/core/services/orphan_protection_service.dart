// ============================================================================
// ORPHAN PROTECTION SERVICE — Global Data Integrity & Dependency Guard
// ============================================================================
import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';

import '../../features/donasi/data/repositories/donation_repository_impl.dart';
import '../constants/app_config.dart';
import '../../services/appwrite_service.dart';
import 'dependency_type.dart';

class OrphanProtectionService {
  OrphanProtectionService._();

  static final TablesDB _tables = TablesDB(AppwriteService.client);

  /// Hitung jumlah dependency terkait berdasarkan collectionId string (backward compatible)
  static Future<Map<String, int>> getDependencyCounts({
    required String parentCollectionId,
    required String parentId,
  }) async {
    if (parentCollectionId == AppConfig.colDonationPrograms) {
      return getDependencyCountsByType(type: DependencyType.donationProgram, parentId: parentId);
    } else if (parentCollectionId == AppConfig.colEvents) {
      return getDependencyCountsByType(type: DependencyType.event, parentId: parentId);
    } else if (parentCollectionId == AppConfig.colPolls) {
      return getDependencyCountsByType(type: DependencyType.poll, parentId: parentId);
    } else if (parentCollectionId == AppConfig.colAlbums) {
      return getDependencyCountsByType(type: DependencyType.album, parentId: parentId);
    }
    return {};
  }

  /// Hitung jumlah dependency terkait untuk suatu entitas induk berdasarkan DependencyType
  static Future<Map<String, int>> getDependencyCountsByType({
    required DependencyType type,
    required String parentId,
  }) async {
    final counts = <String, int>{};
    try {
      switch (type) {
        case DependencyType.donationProgram:
          final donations = await DonationRepositoryImpl().getDonations(programId: parentId);
          counts['Donasi'] = donations.length;
          break;
        case DependencyType.event:
          final regs = await _tables.listRows(
            databaseId: AppConfig.appwriteDatabaseId,
            tableId: AppConfig.colEventRegistrations,
            queries: [Query.equal('event_id', parentId)],
          );
          counts['Pendaftaran Agenda'] = regs.total;
          break;
        case DependencyType.poll:
          final votes = await _tables.listRows(
            databaseId: AppConfig.appwriteDatabaseId,
            tableId: AppConfig.colPollVotes,
            queries: [Query.equal('poll_id', parentId)],
          );
          counts['Suara (Vote)'] = votes.total;
          break;
        case DependencyType.album:
          final items = await _tables.listRows(
            databaseId: AppConfig.appwriteDatabaseId,
            tableId: AppConfig.colGalleries,
            queries: [Query.equal('album_id', parentId)],
          );
          counts['Foto Galeri'] = items.total;
          break;
        case DependencyType.announcement:
        case DependencyType.organizationMember:
        case DependencyType.inventory:
        case DependencyType.hadits:
          break;
      }
    } catch (e) {
      debugPrint('Error checking dependencies for ${type.name}/$parentId: $e');
    }
    return counts;
  }

  /// Periksa apakah entitas dapat dihapus (0 dependencies)
  static Future<bool> canDeleteByType({
    required DependencyType type,
    required String parentId,
  }) async {
    final counts = await getDependencyCountsByType(
      type: type,
      parentId: parentId,
    );
    return counts.values.every((count) => count == 0);
  }

  /// Soft delete master data (is_hidden = true, deleted_at, deleted_by)
  static Future<void> softDelete({
    required String collectionId,
    required String documentId,
    required String userId,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: collectionId,
      rowId: documentId,
      data: {
        'is_hidden': true,
        'deleted_at': now,
        'deleted_by': userId,
      },
    );
  }

  /// Restore soft deleted master data
  static Future<void> restore({
    required String collectionId,
    required String documentId,
  }) async {
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: collectionId,
      rowId: documentId,
      data: {
        'is_hidden': false,
        'deleted_at': null,
        'deleted_by': '',
      },
    );
  }
}
