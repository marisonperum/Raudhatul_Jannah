import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;
import 'package:flutter_test/flutter_test.dart';
import 'package:majelis_taklim_raudhatul_jannah/core/constants/app_config.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/auth/data/data_sources/auth_remote_data_source.dart';

class _FakeFunctions extends Fake implements Functions {
  final Future<models.Execution> Function({
    required String functionId,
    String? body,
    bool? xasync,
    String? path,
    enums.ExecutionMethod? method,
    Map? headers,
    String? scheduledAt,
  }) onCreateExecution;

  _FakeFunctions(this.onCreateExecution);

  @override
  Future<models.Execution> createExecution({
    required String functionId,
    String? body,
    bool? xasync,
    String? path,
    enums.ExecutionMethod? method,
    Map? headers,
    String? scheduledAt,
  }) {
    return onCreateExecution(
      functionId: functionId,
      body: body,
      xasync: xasync,
      path: path,
      method: method,
      headers: headers,
      scheduledAt: scheduledAt,
    );
  }
}

class _FakeAccount extends Fake implements Account {
  final models.User user;
  _FakeAccount(this.user);

  @override
  Future<models.User> get() async => user;
}

class _FakeTablesDB extends Fake implements TablesDB {
  final models.RowList rowList;
  String? updatedDatabaseId;
  String? updatedTableId;
  String? updatedRowId;
  Map? updatedData;

  _FakeTablesDB(this.rowList);

  @override
  Future<models.RowList> listRows({
    required String databaseId,
    required String tableId,
    List<String>? queries,
    String? transactionId,
    bool? total,
    int? ttl,
  }) async {
    return rowList;
  }

  @override
  Future<models.Row> updateRow({
    required String databaseId,
    required String tableId,
    required String rowId,
    Map? data,
    List<String>? permissions,
    String? transactionId,
  }) async {
    updatedDatabaseId = databaseId;
    updatedTableId = tableId;
    updatedRowId = rowId;
    updatedData = data;
    return rowList.rows.first;
  }
}

models.User _dummyUser() => models.User(
      $id: 'user-123',
      $createdAt: '2026-01-01T00:00:00.000Z',
      $updatedAt: '2026-01-01T00:00:00.000Z',
      name: 'Tester',
      registration: '2026-01-01T00:00:00.000Z',
      status: true,
      labels: const [],
      passwordUpdate: '2026-01-01T00:00:00.000Z',
      email: 'tester@example.com',
      phone: '',
      emailVerification: true,
      phoneVerification: false,
      mfa: false,
      prefs: models.Preferences(data: const {}),
      targets: const [],
      accessedAt: '2026-01-01T00:00:00.000Z',
    );

models.Row _dummyProfileRow() => models.Row(
      $id: 'row-abc',
      $sequence: '1',
      $tableId: AppConfig.colUserProfiles,
      $databaseId: AppConfig.appwriteDatabaseId,
      $createdAt: '2026-01-01T00:00:00.000Z',
      $updatedAt: '2026-01-01T00:00:00.000Z',
      $permissions: const [],
      data: const {'user_id': 'user-123', 'fcm_token': ''},
    );

models.Execution _dummyExecution(int statusCode, [String body = '{}']) =>
    models.Execution.fromMap({
      '\$id': 'exec-1',
      '\$createdAt': '2026-01-01T00:00:00.000Z',
      '\$updatedAt': '2026-01-01T00:00:00.000Z',
      '\$permissions': <String>[],
      'resourceId': 'manage-user',
      'resourceType': 'functions',
      'deploymentId': 'dep-1',
      'trigger': 'http',
      'status': 'completed',
      'requestMethod': 'POST',
      'requestPath': '/',
      'requestHeaders': <Map<String, dynamic>>[],
      'responseStatusCode': statusCode,
      'responseBody': body,
      'responseHeaders': <Map<String, dynamic>>[],
      'logs': '',
      'errors': '',
      'duration': 0.1,
    });

void main() {
  group('AuthRemoteDataSource.updateFcmToken', () {
    test('uses manage-user Function when it returns HTTP 200', () async {
      String? capturedBody;
      final tables = _FakeTablesDB(models.RowList(total: 1, rows: [_dummyProfileRow()]));
      final ds = AuthRemoteDataSource(
        account: _FakeAccount(_dummyUser()),
        tables: tables,
        functions: _FakeFunctions(({
          required String functionId,
          String? body,
          bool? xasync,
          String? path,
          enums.ExecutionMethod? method,
          Map? headers,
          String? scheduledAt,
        }) async {
          capturedBody = body;
          return _dummyExecution(200);
        }),
      );

      await ds.updateFcmToken(token: 'fcm-token-xyz');

      expect(jsonDecode(capturedBody!), {
        'action': 'set-fcm-token',
        'token': 'fcm-token-xyz',
      });
      expect(tables.updatedRowId, isNull);
    });

    test('falls back to TablesDB.updateRow when manage-user returns non-200', () async {
      final tables = _FakeTablesDB(models.RowList(total: 1, rows: [_dummyProfileRow()]));
      final ds = AuthRemoteDataSource(
        account: _FakeAccount(_dummyUser()),
        tables: tables,
        functions: _FakeFunctions(({
          required String functionId,
          String? body,
          bool? xasync,
          String? path,
          enums.ExecutionMethod? method,
          Map? headers,
          String? scheduledAt,
        }) async =>
            _dummyExecution(404, 'Not found')),
      );

      await ds.updateFcmToken(token: 'fcm-token-xyz');

      expect(tables.updatedDatabaseId, AppConfig.appwriteDatabaseId);
      expect(tables.updatedTableId, AppConfig.colUserProfiles);
      expect(tables.updatedRowId, 'row-abc');
      expect(tables.updatedData?['fcm_token'], 'fcm-token-xyz');
      expect(tables.updatedData?['updated_at'], isNotNull);
    });

    test('falls back to TablesDB.updateRow when manage-user throws', () async {
      final tables = _FakeTablesDB(models.RowList(total: 1, rows: [_dummyProfileRow()]));
      final ds = AuthRemoteDataSource(
        account: _FakeAccount(_dummyUser()),
        tables: tables,
        functions: _FakeFunctions(({
          required String functionId,
          String? body,
          bool? xasync,
          String? path,
          enums.ExecutionMethod? method,
          Map? headers,
          String? scheduledAt,
        }) async {
          throw AppwriteException('Function not found', 404);
        }),
      );

      await ds.updateFcmToken(token: 'fcm-token-fallback');

      expect(tables.updatedRowId, 'row-abc');
      expect(tables.updatedData?['fcm_token'], 'fcm-token-fallback');
    });
  });
}
