// ============================================================================
// IMPLEMENTASI REPOSITORY — ringkasan beranda
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../data_sources/content_remote_data_source.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/beranda_entities.dart';
import '../../domain/repositories/beranda_repository.dart';

class BerandaRepositoryImpl implements BerandaRepository {
  final ContentRemoteDataSource _remote;

  BerandaRepositoryImpl(this._remote);

  @override
  Future<BerandaEvent?> getNearestEvent() async {
    try {
      final result = await _remote.listRows(
        AppConfig.colEvents,
        queries: [
          Query.equal('status', 'published'),
          Query.orderAsc('start_date'),
          Query.limit(10),
        ],
      );
      final now = DateTime.now().toUtc();
      for (final row in result.rows) {
        final event = _eventFromRow(row);
        if (event.endDate.isAfter(now)) return event;
      }
      return null;
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        return null;
      }
      throw ServerFailure(e.message ?? 'Gagal memuat agenda.', code: e.type);
    }
  }

  @override
  Future<List<BerandaAnnouncement>> getLatestAnnouncements({int limit = 3}) async {
    try {
      final result = await _remote.listRows(
        AppConfig.colAnnouncements,
        queries: [Query.orderDesc('publish_date'), Query.limit(limit)],
      );
      return result.rows.map(_announcementFromRow).toList();
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        return [];
      }
      throw ServerFailure(
        e.message ?? 'Gagal memuat pengumuman.',
        code: e.type,
      );
    }
  }

  @override
  Future<BerandaDonationProgram?> getActiveDonationProgram() async {
    try {
      final result = await _remote.listRows(
        AppConfig.colDonationPrograms,
        queries: [
          Query.equal('status', 'aktif'),
          Query.orderDesc('start_date'),
          Query.limit(1),
        ],
      );
      if (result.total == 0) return null;
      return _programFromRow(result.rows.first);
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        return null;
      }
      throw ServerFailure(
        e.message ?? 'Gagal memuat program donasi.',
        code: e.type,
      );
    }
  }

  @override
  Future<BerandaCashSummary> getCashSummary() async {
    try {
      final result = await _remote.listRows(
        AppConfig.colCashTransactions,
        queries: [
          Query.equal('verification_status', 'verified'),
          Query.limit(100),
        ],
      );
      var saldo = 0.0;
      for (final row in result.rows) {
        final d = row.data;
        final amount = (d['amount'] as num?)?.toDouble() ?? 0;
        if (d['transaction_type'] == 'pemasukan') {
          saldo += amount;
        } else {
          saldo -= amount;
        }
      }
      return BerandaCashSummary(saldo: saldo);
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        return const BerandaCashSummary(saldo: 0.0);
      }
      throw ServerFailure(e.message ?? 'Gagal memuat saldo kas.', code: e.type);
    }
  }

  static BerandaEvent _eventFromRow(models.Row row) {
    final d = row.data;
    return BerandaEvent(
      title: d['title'] as String? ?? '',
      location: d['location'] as String? ?? '',
      startDate: DateTime.parse(d['start_date'] as String),
      endDate: DateTime.parse(d['end_date'] as String),
      category: d['category'] as String? ?? 'lainnya',
    );
  }

  static BerandaAnnouncement _announcementFromRow(models.Row row) {
    final d = row.data;
    return BerandaAnnouncement(
      title: d['title'] as String? ?? '',
      publishDate: DateTime.parse(d['publish_date'] as String),
    );
  }

  static BerandaDonationProgram _programFromRow(models.Row row) {
    final d = row.data;
    return BerandaDonationProgram(
      title: d['title'] as String? ?? '',
      targetAmount: (d['target_amount'] as num?)?.toDouble() ?? 0,
      collectedAmount: (d['collected_amount'] as num?)?.toDouble() ?? 0,
    );
  }
}
