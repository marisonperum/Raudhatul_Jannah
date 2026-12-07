// ============================================================================
// IMPLEMENTASI REPOSITORY DONASI — data layer (CRUD via Appwrite TablesDB)
// ============================================================================
import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/donation_entities.dart';
import '../../domain/repositories/donation_repository.dart';

class DonationRepositoryImpl implements DonationRepository {
  final TablesDB _tables;
  final Functions _functions;

  DonationRepositoryImpl({TablesDB? tables, Functions? functions})
      : _tables = tables ?? TablesDB(AppwriteService.client),
        _functions = functions ?? Functions(AppwriteService.client);

  // ---------------- Program ----------------

  @override
  Future<List<DonationProgram>> getPrograms({
    bool includeDrafts = false,
    int limit = 50,
  }) async {
    try {
      final queries = <String>[
        Query.orderDesc('start_date'),
        Query.limit(limit),
      ];
      if (!includeDrafts) queries.add(Query.equal('status', 'aktif'));
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonationPrograms,
        queries: queries,
      );
      return result.rows.map(_programFromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat program donasi.',
        code: e.type,
      );
    }
  }

  @override
  Future<DonationProgram> createProgram({
    required String title,
    required String description,
    required double targetAmount,
    required String accountNumber,
    required String accountName,
    required DateTime startDate,
    DateTime? endDate,
    required String createdBy,
    bool asDraft = false,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonationPrograms,
        rowId: ID.unique(),
        data: {
          'title': title,
          'description': description,
          'banner_url': '',
          'target_amount': targetAmount,
          'collected_amount': 0.0,
          'account_number': accountNumber,
          'account_name': accountName,
          'status': asDraft ? 'draft' : 'aktif',
          'start_date': startDate.toUtc().toIso8601String(),
          'end_date': endDate?.toUtc().toIso8601String(),
          'created_at': now,
          'updated_at': now,
          'created_by': createdBy,
        },
      );
      return _programFromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menyimpan program donasi.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> updateProgram(
    String id, {
    required String title,
    required String description,
    required double targetAmount,
    required String accountNumber,
    required String accountName,
    required DateTime startDate,
    DateTime? endDate,
    required String status,
  }) async {
    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonationPrograms,
        rowId: id,
        data: {
          'title': title,
          'description': description,
          'target_amount': targetAmount,
          'account_number': accountNumber,
          'account_name': accountName,
          'start_date': startDate.toUtc().toIso8601String(),
          'end_date': endDate?.toUtc().toIso8601String(),
          'status': status,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui program donasi.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteProgram(String id) async {
    try {
      final counts = await OrphanProtectionService.getDependencyCounts(
        parentCollectionId: AppConfig.colDonationPrograms,
        parentId: id,
      );
      final totalDonations = counts['Donasi'] ?? 0;
      if (totalDonations > 0) {
        throw ServerFailure('Program masih memiliki data donasi ($totalDonations donasi terhubung). Batalkan penghapusan.');
      }

      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonationPrograms,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus program donasi.',
        code: e.type,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Gagal menghapus program: $e');
    }
  }

  // ---------------- Donasi ----------------

  @override
  Future<List<Donation>> getDonations({String? programId, int limit = 100}) async {
    try {
      final queries = <String>[
        Query.orderDesc('donation_date'),
      ];
      if (programId != null && programId.isNotEmpty) {
        queries.add(Query.equal('program_id', programId));
      }
      final rows = await _fetchAllPages(AppConfig.colDonations, queries);
      return rows.map(_donationFromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat daftar donasi.',
        code: e.type,
      );
    }
  }

  /// Mengambil semua baris lewat pagination offset (halaman 100, maksimum
  /// 1000 baris) agar riwayat donasi tidak terpotong batas 100 baris.
  Future<List<models.Row>> _fetchAllPages(
    String tableId,
    List<String> baseQueries,
  ) async {
    const pageSize = 100;
    const maxRows = 1000;
    final all = <models.Row>[];
    while (all.length < maxRows) {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: tableId,
        queries: [
          ...baseQueries,
          Query.limit(pageSize),
          Query.offset(all.length),
        ],
      );
      all.addAll(result.rows);
      if (result.rows.length < pageSize) break;
    }
    return all;
  }

  @override
  Future<Donation> createDonation({
    required String programId,
    required String donorName,
    required double amount,
    required DateTime donationDate,
    String note = '',
    required String createdBy,
    List<String> creatorTeams = const [],
    bool isAnonymous = false,
    String proofImage = '',
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonations,
        rowId: ID.unique(),
        permissions: [
          for (final t in creatorTeams) ...[
            Permission.read(Role.team(t)),
            Permission.update(Role.team(t)),
          ],
        ],
        data: {
          'program_id': programId,
          'donor_name': donorName,
          'amount': amount,
          'donation_date': donationDate.toUtc().toIso8601String(),
          'status': 'menunggu',
          'note': note,
          'created_at': now,
          'updated_at': now,
          'created_by': createdBy,
          'is_anonymous': isAnonymous,
          'proof_image': proofImage,
        },
      );
      return _donationFromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal membuat donasi.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> verifyDonation({
    required String donationId,
    required String programId,
    required double amount,
    String verifiedBy = '',
  }) async {
    await _executeDonationAction({
      'donationId': donationId,
      'programId': programId,
      'amount': amount,
      'status': 'terverifikasi',
      'verifiedBy': verifiedBy,
    }, gagal: 'Gagal memverifikasi donasi.');
  }

  @override
  Future<void> rejectDonation(String donationId, {String verifiedBy = ''}) async {
    await _executeDonationAction({
      'donationId': donationId,
      'status': 'ditolak',
      'verifiedBy': verifiedBy,
    }, gagal: 'Gagal menolak donasi.');
  }

  Future<void> _executeDonationAction(
    Map<String, dynamic> payload, {
    required String gagal,
  }) async {
    try {
      final execution = await _functions.createExecution(
        functionId: 'manage-user',
        body: jsonEncode({
          'action': 'verify-donation',
          ...payload,
        }),
        xasync: false,
        method: enums.ExecutionMethod.pOST,
      );
      if (execution.responseStatusCode != 200) {
        String message = gagal;
        try {
          final decoded =
              jsonDecode(execution.responseBody) as Map<String, dynamic>;
          message = decoded['message'] as String? ?? message;
        } catch (_) {}
        throw ServerFailure(message);
      }
    } on AppwriteException catch (e) {
      throw ServerFailure(e.message ?? gagal, code: e.type);
    }
  }

  @override
  Future<void> deleteDonation(String donationId) async {
    try {
      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonations,
        rowId: donationId,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus donasi.',
        code: e.type,
      );
    }
  }

  // ---------------- Mapper ----------------

  static DonationProgram _programFromRow(models.Row row) {
    final d = row.data;
    return DonationProgram(
      id: row.$id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      bannerUrl: d['banner_url'] as String? ?? '',
      targetAmount: (d['target_amount'] as num?)?.toDouble() ?? 0,
      collectedAmount: (d['collected_amount'] as num?)?.toDouble() ?? 0,
      accountNumber: d['account_number'] as String? ?? '',
      accountName: d['account_name'] as String? ?? '',
      status: d['status'] as String? ?? 'aktif',
      startDate: DateTime.tryParse(d['start_date'] as String? ?? '') ??
          DateTime.now().toUtc(),
      endDate: DateTime.tryParse(d['end_date'] as String? ?? ''),
      createdBy: d['created_by'] as String? ?? '',
    );
  }

  static Donation _donationFromRow(models.Row row) {
    final d = row.data;
    final rawStatus = (d['status'] as String?) ??
        (d['verification_status'] as String?) ??
        'menunggu';
    return Donation(
      id: row.$id,
      programId: d['program_id'] as String? ?? '',
      donorName: d['donor_name'] as String? ?? '',
      amount: (d['amount'] as num?)?.toDouble() ?? 0,
      donationDate: DateTime.tryParse(d['donation_date'] as String? ?? '') ??
          DateTime.now().toUtc(),
      status: rawStatus,
      note: d['note'] as String? ?? '',
      createdBy: d['created_by'] as String? ?? '',
      verifiedBy: d['verified_by'] as String? ?? '',
      isAnonymous: (d['is_anonymous'] as bool?) ?? false,
      proofImage: d['proof_image'] as String? ?? '',
    );
  }
}
