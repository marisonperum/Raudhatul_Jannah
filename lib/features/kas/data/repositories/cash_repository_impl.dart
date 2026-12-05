// ============================================================================
// IMPLEMENTASI REPOSITORY KAS — data layer (CRUD via Appwrite TablesDB)
// ============================================================================
import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/cash_entity.dart';
import '../../domain/repositories/cash_repository.dart';

class CashRepositoryImpl implements CashRepository {
  final TablesDB _tables;
  final Functions _functions;

  CashRepositoryImpl({TablesDB? tables, Functions? functions})
      : _tables = tables ?? TablesDB(AppwriteService.client),
        _functions = functions ?? Functions(AppwriteService.client);

  @override
  Future<List<CashTransaction>> getTransactions({
    String verificationStatus = 'Semua',
    int? year,
    int limit = 100,
  }) async {
    try {
      final queries = <String>[
        Query.orderDesc('transaction_date'),
      ];
      if (verificationStatus != 'Semua' && verificationStatus.isNotEmpty) {
        queries.add(Query.equal('verification_status', verificationStatus));
      }
      if (year != null) {
        queries.add(Query.greaterThanEqual(
            'transaction_date', DateTime(year).toUtc().toIso8601String()));
        queries.add(Query.lessThan(
            'transaction_date',
            DateTime(year + 1)
                .toUtc()
                .toIso8601String()));
      }
      final rows = await _fetchAllPages(AppConfig.colCashTransactions, queries);
      return rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat transaksi kas.',
        code: e.type,
      );
    }
  }

  /// Mengambil semua baris lewat pagination offset (halaman 100, maksimum
  /// 1000 baris) agar laporan tidak terpotong batas 100 baris per permintaan.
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
  Future<CashTransaction> createTransaction({
    required String transactionType,
    required String description,
    required double amount,
    required DateTime transactionDate,
    required String createdBy,
    List<String> creatorTeams = const ['pengurus'],
    String proofImage = '',
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      // Appwrite hanya mengizinkan user memberi permission team yang
      // diikutinya — permission row diturunkan dari team pembuat saja.
      // Hak baca verifikator (team ketua/pengurus/super_admin) dijamin
      // lewat permission level koleksi, bukan per row.
      final rowPerms = <String>[
        for (final t in creatorTeams) ...[
          Permission.read(Role.team(t)),
          Permission.update(Role.team(t)),
        ],
      ];
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colCashTransactions,
        rowId: ID.unique(),
        permissions: rowPerms,
        data: {
          'transaction_type': transactionType,
          'description': description,
          'amount': amount,
          'transaction_date': transactionDate.toUtc().toIso8601String(),
          'verification_status': 'pending',
          'verified_by': '',
          'created_at': now,
          'updated_at': now,
          'created_by': createdBy,
          'proof_image': proofImage,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menyimpan transaksi kas.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> updateTransaction(
    String id, {
    required String transactionType,
    required String description,
    required double amount,
    required DateTime transactionDate,
  }) async {
    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colCashTransactions,
        rowId: id,
        data: {
          'transaction_type': transactionType,
          'description': description,
          'amount': amount,
          'transaction_date': transactionDate.toUtc().toIso8601String(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui transaksi kas.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> setVerificationStatus(
    String id, {
    required String status,
    required String verifiedBy,
  }) async {
    try {
      // Verifikasi dijalankan sisi server (fungsi manage-user) agar Ketua
      // dapat memverifikasi transaksi yang dibuat pengurus mana pun —
      // sesuatu yang tidak mungkin via permission row client-side.
      final execution = await _functions.createExecution(
        functionId: 'manage-user',
        body: jsonEncode({
          'action': 'verify-cash',
          'rowId': id,
          'status': status,
          'verifiedBy': verifiedBy,
        }),
        xasync: false,
        method: enums.ExecutionMethod.pOST,
      );
      if (execution.responseStatusCode != 200) {
        String message = 'Gagal memverifikasi transaksi.';
        try {
          final decoded =
              jsonDecode(execution.responseBody) as Map<String, dynamic>;
          message = decoded['message'] as String? ?? message;
        } catch (_) {}
        throw ServerFailure(message);
      }
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memverifikasi transaksi.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colCashTransactions,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus transaksi kas.',
        code: e.type,
      );
    }
  }

  static CashTransaction _fromRow(models.Row row) {
    final d = row.data;
    return CashTransaction(
      id: row.$id,
      transactionType: d['transaction_type'] as String? ?? 'pemasukan',
      description: d['description'] as String? ?? '',
      amount: (d['amount'] as num?)?.toDouble() ?? 0,
      transactionDate:
          DateTime.tryParse(d['transaction_date'] as String? ?? '') ??
              DateTime.now().toUtc(),
      verificationStatus:
          d['verification_status'] as String? ?? 'pending',
      verifiedBy: d['verified_by'] as String? ?? '',
      verifiedAt: DateTime.tryParse(d['verified_at'] as String? ?? ''),
      createdBy: d['created_by'] as String? ?? '',
      proofImage: d['proof_image'] as String? ?? '',
    );
  }
}
