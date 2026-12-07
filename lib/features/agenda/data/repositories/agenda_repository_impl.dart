// ============================================================================
// IMPLEMENTASI REPOSITORY AGENDA — data layer (CRUD via Appwrite TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/dependency_type.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/agenda_entity.dart';
import '../../domain/repositories/agenda_repository.dart';

class AgendaRepositoryImpl implements AgendaRepository {
  final TablesDB _tables;

  AgendaRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  List<String> _queries({
    required bool includeDrafts,
    String? category,
    required int limit,
  }) {
    // Urutan dasar naik per start_date; penyortiran final (mendatang dulu,
    // lalu yang sudah lewat) dilakukan di _sortByRelevance.
    final queries = <String>[Query.orderAsc('start_date'), Query.limit(limit)];
    if (!includeDrafts) queries.add(Query.equal('status', 'published'));
    if (category != null && category != 'Semua') {
      queries.add(Query.equal('category', category));
    }
    return queries;
  }

  @override
  Future<List<AgendaEvent>> getEvents({
    bool includeDrafts = false,
    String? category,
    int limit = 50,
  }) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEvents,
        queries: _queries(
          includeDrafts: includeDrafts,
          category: category,
          limit: limit,
        ),
      );
      final events = result.rows.map(_fromRow).toList();
      _sortByRelevance(events);
      return events;
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat agenda kegiatan.',
        code: e.type,
      );
    }
  }

  /// Agenda mendatang tampil lebih dulu (terdekat di paling atas),
  /// kemudian yang sudah lewat dari yang paling baru selesai.
  void _sortByRelevance(List<AgendaEvent> events) {
    final now = DateTime.now().toUtc();
    bool upcoming(AgendaEvent e) => e.startDate.isAfter(now);
    events.sort((a, b) {
      final aUp = upcoming(a);
      final bUp = upcoming(b);
      if (aUp != bUp) return aUp ? -1 : 1;
      return aUp
          ? a.startDate.compareTo(b.startDate)
          : b.startDate.compareTo(a.startDate);
    });
  }

  @override
  Future<AgendaEvent> createEvent({
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    required String createdBy,
    bool asDraft = false,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEvents,
        rowId: ID.unique(),
        data: {
          'title': title,
          'description': description,
          'category': category,
          'banner_url': '',
          'location': location,
          'start_date': startDate.toUtc().toIso8601String(),
          'end_date': endDate.toUtc().toIso8601String(),
          'status': asDraft ? 'draft' : 'published',
          'created_at': now,
          'updated_at': now,
          'created_by': createdBy,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menyimpan agenda.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> updateEvent(
    String id, {
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    required String status,
  }) async {
    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEvents,
        rowId: id,
        data: {
          'title': title,
          'description': description,
          'category': category,
          'location': location,
          'start_date': startDate.toUtc().toIso8601String(),
          'end_date': endDate.toUtc().toIso8601String(),
          'status': status,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui agenda.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteEvent(String id) async {
    try {
      final counts = await OrphanProtectionService.getDependencyCountsByType(
        type: DependencyType.event,
        parentId: id,
      );
      final totalRegs = counts['Pendaftaran Agenda'] ?? 0;
      if (totalRegs > 0) {
        throw ServerFailure('Agenda masih memiliki data pendaftaran jamaah ($totalRegs pendaftar). Batalkan penghapusan.');
      }

      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEvents,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus agenda.',
        code: e.type,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Gagal menghapus agenda: $e');
    }
  }

  static AgendaEvent _fromRow(models.Row row) {
    final d = row.data;
    return AgendaEvent(
      id: row.$id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      category: d['category'] as String? ?? 'lainnya',
      bannerUrl: d['banner_url'] as String? ?? '',
      location: d['location'] as String? ?? '',
      startDate: DateTime.tryParse(d['start_date'] as String? ?? '') ??
          DateTime.now().toUtc(),
      endDate: DateTime.tryParse(d['end_date'] as String? ?? '') ??
          DateTime.now().toUtc(),
      status: d['status'] as String? ?? 'published',
      createdAt: DateTime.tryParse(d['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}
