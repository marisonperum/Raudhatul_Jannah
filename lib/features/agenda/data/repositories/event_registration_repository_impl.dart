// ============================================================================
// IMPLEMENTASI REPOSITORY PENDAFTARAN KEGIATAN — Appwrite TablesDB
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/event_registration_entity.dart';
import '../../domain/repositories/event_registration_repository.dart';

class EventRegistrationRepositoryImpl implements EventRegistrationRepository {
  final TablesDB _tables;

  EventRegistrationRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  @override
  Future<EventRegistration> register({
    required String eventId,
    required String userId,
    required String userName,
    List<String> creatorTeams = const [],
  }) async {
    try {
      // Cegah duplikat: bila sudah terdaftar, kembalikan pendaftaran lama.
      final existing = await findRegistration(
        eventId: eventId,
        userId: userId,
      );
      if (existing != null) return existing;

      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEventRegistrations,
        rowId: ID.unique(),
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.update(Role.user(userId)),
          Permission.delete(Role.user(userId)),
          // Appwrite melarang user memberi permission team yang tidak
          // diikutinya — team pembuat ditambahkan bila ada (pola donasi).
          for (final t in creatorTeams) Permission.read(Role.team(t)),
        ],
        data: {
          'event_id': eventId,
          'user_id': userId,
          'user_name': userName,
          'created_at': now,
          'updated_at': now,
          'created_by': userId,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal mendaftarkan kehadiran.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> cancel(String registrationId) async {
    try {
      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEventRegistrations,
        rowId: registrationId,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal membatalkan pendaftaran.',
        code: e.type,
      );
    }
  }

  @override
  Future<EventRegistration?> findRegistration({
    required String eventId,
    required String userId,
  }) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEventRegistrations,
        queries: [
          Query.equal('event_id', eventId),
          Query.equal('user_id', userId),
          Query.limit(1),
        ],
      );
      if (result.rows.isEmpty) return null;
      return _fromRow(result.rows.first);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memeriksa pendaftaran.',
        code: e.type,
      );
    }
  }

  @override
  Future<List<EventRegistration>> listByUser(String userId) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEventRegistrations,
        queries: [
          Query.equal('user_id', userId),
          Query.orderDesc('\$createdAt'),
          Query.limit(200),
        ],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat daftar pendaftaran.',
        code: e.type,
      );
    }
  }

  static EventRegistration _fromRow(models.Row row) {
    final d = row.data;
    return EventRegistration(
      id: row.$id,
      eventId: d['event_id'] as String? ?? '',
      userId: d['user_id'] as String? ?? '',
      userName: d['user_name'] as String? ?? '',
      createdAt:
          DateTime.tryParse(d['created_at'] as String? ?? '') ??
              DateTime.now().toUtc(),
    );
  }
}
