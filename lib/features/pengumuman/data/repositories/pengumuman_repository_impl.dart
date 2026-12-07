// ============================================================================
// IMPLEMENTASI REPOSITORY PENGUMUMAN — data layer (CRUD via Appwrite TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/dependency_type.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/pengumuman_entity.dart';
import '../../domain/repositories/pengumuman_repository.dart';

class PengumumanRepositoryImpl implements PengumumanRepository {
  final TablesDB _tables;

  PengumumanRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  static const List<String> _romanMonths = [
    'I', 'II', 'III', 'IV', 'V', 'VI',
    'VII', 'VIII', 'IX', 'X', 'XI', 'XII',
  ];

  static String _generateLetterNumber(int count, DateTime date) {
    final seq = (count + 1).toString().padLeft(3, '0');
    final romanMonth = _romanMonths[date.month - 1];
    return '$seq/MT-RJ/UND/$romanMonth/${date.year}';
  }

  @override
  Future<List<PengumumanItem>> getAnnouncements({int limit = 50}) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        queries: [Query.orderDesc('publish_date'), Query.limit(limit)],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat pengumuman.',
        code: e.type,
      );
    }
  }

  @override
  Future<PengumumanItem> createAnnouncement({
    required String title,
    required String content,
    required String createdBy,
    bool isUndangan = false,
    String? targetBlok,
    String communicationType = 'announcement',
    String priorityLevel = 'Normal',
    String targetBlock = 'Semua Blok',
    DateTime? eventDate,
    String eventStartTime = '',
    String eventEndTime = '',
    String eventLocation = '',
    String letterNumber = '',
    String pdfUrl = '',
  }) async {
    final now = DateTime.now();
    final nowIso = now.toUtc().toIso8601String();

    // Hitung count untuk nomor surat otomatis jika letterNumber kosong
    String autoLetterNumber = letterNumber;
    if (autoLetterNumber.isEmpty && (isUndangan || communicationType == 'official_invitation')) {
      try {
        final existing = await _tables.listRows(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colAnnouncements,
          queries: [Query.limit(500)],
        );
        autoLetterNumber = _generateLetterNumber(existing.total, now);
      } catch (_) {
        autoLetterNumber = '042/MT-RJ/UND/${_romanMonths[now.month - 1]}/${now.year}';
      }
    }

    final block = targetBlok ?? targetBlock;

    final fullData = {
      'title': title,
      'content': content,
      'attachment_url': pdfUrl,
      'publish_date': nowIso,
      'created_at': nowIso,
      'updated_at': nowIso,
      'created_by': createdBy,
      'is_undangan': isUndangan || communicationType == 'official_invitation',
      'target_blok': block,
      'communication_type': communicationType,
      'priority_level': priorityLevel,
      'target_block': block,
      'event_date': eventDate?.toUtc().toIso8601String(),
      'event_start_time': eventStartTime,
      'event_end_time': eventEndTime,
      'event_location': eventLocation,
      'letter_number': autoLetterNumber,
      'pdf_url': pdfUrl,
    };

    try {
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        rowId: ID.unique(),
        data: fullData,
      );
      return _fromRow(row);
    } on AppwriteException catch (_) {
      // Fallback 1: Payload standar jika beberapa kolom kustom belum dibuat di Appwrite
      try {
        final fallbackData1 = {
          'title': title,
          'content': content,
          'attachment_url': pdfUrl,
          'publish_date': nowIso,
          'created_at': nowIso,
          'updated_at': nowIso,
          'created_by': createdBy,
          'is_undangan': isUndangan || communicationType == 'official_invitation',
          'target_blok': block,
        };
        final row = await _tables.createRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colAnnouncements,
          rowId: ID.unique(),
          data: fallbackData1,
        );
        return _fromRow(row);
      } on AppwriteException catch (_) {
        // Fallback 2: Payload minimal
        try {
          final fallbackData2 = {
            'title': title,
            'content': content,
            'attachment_url': pdfUrl,
            'publish_date': nowIso,
            'created_at': nowIso,
            'updated_at': nowIso,
            'created_by': createdBy,
          };
          final row = await _tables.createRow(
            databaseId: AppConfig.appwriteDatabaseId,
            tableId: AppConfig.colAnnouncements,
            rowId: ID.unique(),
            data: fallbackData2,
          );
          return _fromRow(row);
        } on AppwriteException catch (e2) {
          throw ServerFailure(
            e2.message ?? 'Gagal menyimpan pengumuman.',
            code: e2.type,
          );
        }
      }
    }
  }

  @override
  Future<void> updateAnnouncement(
    String id, {
    required String title,
    required String content,
    bool isUndangan = false,
    String? targetBlok,
    String communicationType = 'announcement',
    String priorityLevel = 'Normal',
    String targetBlock = 'Semua Blok',
    DateTime? eventDate,
    String eventStartTime = '',
    String eventEndTime = '',
    String eventLocation = '',
    String letterNumber = '',
    String pdfUrl = '',
  }) async {
    final block = targetBlok ?? targetBlock;
    final fullData = {
      'title': title,
      'content': content,
      'is_undangan': isUndangan || communicationType == 'official_invitation',
      'target_blok': block,
      'communication_type': communicationType,
      'priority_level': priorityLevel,
      'target_block': block,
      'event_date': eventDate?.toUtc().toIso8601String(),
      'event_start_time': eventStartTime,
      'event_end_time': eventEndTime,
      'event_location': eventLocation,
      if (letterNumber.isNotEmpty) 'letter_number': letterNumber,
      'pdf_url': pdfUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        rowId: id,
        data: fullData,
      );
    } on AppwriteException catch (_) {
      try {
        final fallbackData = {
          'title': title,
          'content': content,
          'is_undangan': isUndangan || communicationType == 'official_invitation',
          'target_blok': block,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        };
        await _tables.updateRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colAnnouncements,
          rowId: id,
          data: fallbackData,
        );
      } on AppwriteException catch (e2) {
        throw ServerFailure(
          e2.message ?? 'Gagal memperbarui pengumuman.',
          code: e2.type,
        );
      }
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    try {
      final counts = await OrphanProtectionService.getDependencyCountsByType(
        type: DependencyType.announcement,
        parentId: id,
      );
      if (counts.values.any((c) => c > 0)) {
        throw ServerFailure('Pengumuman masih memiliki data terhubung. Batalkan penghapusan.');
      }

      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus pengumuman.',
        code: e.type,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Gagal menghapus pengumuman: $e');
    }
  }

  static PengumumanItem _fromRow(models.Row row) {
    final d = row.data;
    final isUnd = (d['is_undangan'] as bool?) ?? false;

    final commTypeRaw = (d['communication_type'] ?? '').toString();
    final commType = commTypeRaw.isNotEmpty
        ? commTypeRaw
        : (isUnd ? 'official_invitation' : 'announcement');

    final blockRaw = (d['target_block'] ?? d['target_blok'] ?? '').toString();
    final block = blockRaw.isNotEmpty ? blockRaw : 'Semua Blok';

    final priorityRaw = (d['priority_level'] ?? d['priority'] ?? '').toString();
    final priority = priorityRaw.isNotEmpty ? priorityRaw : 'Normal';

    final eventDateRaw = d['event_date']?.toString();

    return PengumumanItem(
      id: row.$id,
      title: (d['title'] ?? '').toString(),
      content: (d['content'] ?? '').toString(),
      attachmentUrl: (d['attachment_url'] ?? d['pdf_url'] ?? '').toString(),
      publishDate: DateTime.tryParse((d['publish_date'] ?? '').toString()) ??
          DateTime.now().toUtc(),
      isUndangan: isUnd || commType == 'official_invitation',
      targetBlok: block,
      communicationType: commType,
      priorityLevel: priority,
      targetBlock: block,
      eventDate: (eventDateRaw != null && eventDateRaw.isNotEmpty)
          ? DateTime.tryParse(eventDateRaw)
          : null,
      eventStartTime: (d['event_start_time'] ?? '').toString(),
      eventEndTime: (d['event_end_time'] ?? '').toString(),
      eventLocation: (d['event_location'] ?? '').toString(),
      letterNumber: (d['letter_number'] ?? '').toString(),
      pdfUrl: (d['pdf_url'] ?? d['attachment_url'] ?? '').toString(),
      createdBy: (d['created_by'] ?? '').toString(),
    );
  }
}
