// ============================================================================
// POLL REPOSITORY IMPL V2 — Pure Online-First (Zero Mock, Zero Fallback)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/dependency_type.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/poll_entity_v2.dart';
import '../../domain/repositories/poll_repository_v2.dart';

class PollRepositoryImplV2 implements PollRepositoryV2 {
  final TablesDB _tables;

  PollRepositoryImplV2({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  Future<int> _fetchActiveJamaahCount() async {
    try {
      final res = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        queries: [
          Query.equal('status', 'aktif'),
          Query.limit(1),
        ],
      );
      return res.total > 0 ? res.total : 0;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<List<PollEntityV2>> getPolls(String currentUserId) async {
    final activeJamaahCount = await _fetchActiveJamaahCount();
    final pollRows = await _tables.listRows(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      queries: [Query.orderDesc('created_at')],
    );

    if (pollRows.rows.isNotEmpty) {
      if (kDebugMode) {
        debugPrint(
            'Appwrite Polls schema keys found: ${pollRows.rows.first.data.keys}');
      }
    }

    if (pollRows.rows.isEmpty) {
      return const [];
    }

    List<PollEntityV2> polls = [];
    for (final doc in pollRows.rows) {
      final pollId = doc.$id;
      final data = doc.data;

      // Fetch options for this poll
      final optRows = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollOptions,
        queries: [Query.equal('poll_id', pollId), Query.orderAsc('sort_order')],
      );

      final options = optRows.rows.map((opt) {
        final od = opt.data;
        return PollOptionV2(
          id: opt.$id,
          pollId: od['pollId'] ?? od['poll_id'] ?? pollId,
          optionText: od['optionText'] ?? od['option_text'] ?? od['text'] ?? '',
          sortOrder: od['sortOrder'] ?? od['sort_order'] ?? 0,
          voteCount: od['voteCount'] ?? od['vote_count'] ?? 0,
        );
      }).toList();

      // Check user votes
      final voteRows = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollVotes,
        queries: [
          Query.equal('poll_id', pollId),
          Query.equal('user_id', currentUserId)
        ],
      );

      final votedOptIds = voteRows.rows
          .map((v) =>
              (v.data['optionId'] ?? v.data['option_id'] ?? '') as String)
          .toList();

      polls.add(PollEntityV2(
        id: pollId,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        startDate:
            DateTime.tryParse(data['startDate'] ?? data['start_date'] ?? '') ??
                DateTime.now(),
        endDate: DateTime.tryParse(data['endDate'] ?? data['end_date'] ?? '') ??
            DateTime.now().add(const Duration(days: 3)),
        isAnonymous: data['isAnonymous'] ?? data['is_anonymous'] ?? false,
        allowMultipleChoice: data['allowMultipleChoice'] ??
            data['allow_multiple_choice'] ??
            false,
        totalVotes: data['totalVotes'] ?? data['total_votes'] ?? 0,
        createdBy: data['createdBy'] ?? data['created_by'] ?? '',
        createdByName: data['createdByName'] ?? data['created_by_name'] ?? '',
        creatorRole: data['creatorRole'] ?? data['creator_role'] ?? 'Pengurus',
        options: options,
        userVotedOptionIds: votedOptIds,
        createdAt:
            DateTime.tryParse(data['createdAt'] ?? data['created_at'] ?? '') ??
                DateTime.now(),
        updatedAt:
            DateTime.tryParse(data['updatedAt'] ?? data['updated_at'] ?? '') ??
                DateTime.now(),
        totalActiveJamaah: activeJamaahCount,
      ));
    }

    _checkClosingReminders(polls);
    return polls;
  }

  Future<void> _checkClosingReminders(List<PollEntityV2> polls) async {
    final now = DateTime.now();
    for (final poll in polls) {
      if (poll.status == PollStatus.active) {
        final hoursLeft = poll.endDate.difference(now).inHours;
        if (hoursLeft <= 6 && hoursLeft >= 0) {
          try {
            final existing = await _tables.listRows(
              databaseId: AppConfig.appwriteDatabaseId,
              tableId: AppConfig.colNotifications,
              queries: [
                Query.equal('reference_id', poll.id),
                Query.equal('type', 'reminder_closing')
              ],
            );
            if (existing.rows.isEmpty) {
              await _tables.createRow(
                databaseId: AppConfig.appwriteDatabaseId,
                tableId: AppConfig.colNotifications,
                rowId: ID.unique(),
                data: {
                  'title': '⏳ Musyawarah Segera Ditutup',
                  'message':
                      'Musyawarah "${poll.title}" akan segera ditutup dalam waktu kurang dari 6 jam. Sampaikan pendapat Anda sebelum polling berakhir.',
                  'type': 'reminder_closing',
                  'reference_id': poll.id,
                  'is_read': false,
                  'created_at': DateTime.now().toUtc().toIso8601String(),
                },
              );
            }
          } catch (_) {}
        }
      }
    }
  }

  @override
  Future<PollEntityV2> getPollDetail(
      String pollId, String currentUserId) async {
    final polls = await getPolls(currentUserId);
    return polls.firstWhere((p) => p.id == pollId,
        orElse: () => throw Exception('Data polling tidak tersedia'));
  }

  @override
  Future<void> createPoll(PollEntityV2 poll, List<String> optionTexts) async {
    final nowStr = DateTime.now().toUtc().toIso8601String();
    final startDate = poll.startDate.toUtc().toIso8601String();
    final endDate = poll.endDate.toUtc().toIso8601String();
    final pollRow = {
      'title': poll.title,
      'description': poll.description,
      'status': poll.status.name,
      'startDate': startDate,
      'endDate': endDate,
      'participantCount': poll.totalActiveJamaah,
      'options': optionTexts.join(', '),
      'start_date': startDate,
      'end_date': endDate,
      'total_votes': 0,
      'created_by': poll.createdBy,
      'created_by_name': poll.createdByName,
      'creator_role': poll.creatorRole,
      'created_at': nowStr,
      'updated_at': nowStr,
      'is_anonymous': poll.isAnonymous,
      'allow_multiple_choice': poll.allowMultipleChoice,
    };

    final pollRowResult = await _tables.createRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      rowId: poll.id,
      data: pollRow,
    );
    final createdPollId = pollRowResult.$id;

    for (int i = 0; i < optionTexts.length; i++) {
      await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollOptions,
        rowId: ID.unique(),
        data: {
          'poll_id': createdPollId,
          'option_text': optionTexts[i],
          'sort_order': i + 1,
          'vote_count': 0,
          'created_at': nowStr,
          'updated_at': nowStr,
        },
      );
    }

    try {
      await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colNotifications,
        rowId: ID.unique(),
        data: {
          'title': '📋 Musyawarah Baru',
          'message':
              'Ada polling baru "${poll.title}" yang membutuhkan partisipasi Anda. Silakan berikan pendapat terbaik Anda.',
          'type': 'musyawarah',
          'reference_id': createdPollId,
          'is_read': false,
          'created_at': nowStr,
        },
      );
    } catch (_) {}
  }

  @override
  Future<void> updatePoll(PollEntityV2 poll) async {
    final nowStr = DateTime.now().toUtc().toIso8601String();
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      rowId: poll.id,
      data: {
        'title': poll.title,
        'description': poll.description,
        'status': poll.status.name,
        'startDate': poll.startDate.toUtc().toIso8601String(),
        'endDate': poll.endDate.toUtc().toIso8601String(),
        'start_date': poll.startDate.toUtc().toIso8601String(),
        'end_date': poll.endDate.toUtc().toIso8601String(),
        'participantCount': poll.totalActiveJamaah,
        'is_anonymous': poll.isAnonymous,
        'allow_multiple_choice': poll.allowMultipleChoice,
        'total_votes': poll.totalVotes,
        'created_by': poll.createdBy,
        'created_by_name': poll.createdByName,
        'creator_role': poll.creatorRole,
        'updated_at': nowStr,
      },
    );
  }

  @override
  Future<void> deletePoll(
      String pollId, String currentUserId, String currentUserRole) async {
    final roleLower = currentUserRole.toLowerCase().replaceAll(' ', '').replaceAll('_', '');

    // High level management roles that can delete ANY musyawarah/poll
    final isLeaderOrAdmin = roleLower == 'ketua' ||
        roleLower == 'superadmin' ||
        roleLower == 'admin' ||
        roleLower == 'pembina';

    final doc = await _tables.getRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      rowId: pollId,
    );

    final creatorId = (doc.data['created_by'] ?? doc.data['createdBy'] ?? '').toString();
    final isCreator = currentUserId.isNotEmpty && creatorId == currentUserId;

    if (!isLeaderOrAdmin && !isCreator) {
      throw Exception(
          'Akses ditolak: Anda tidak memiliki izin untuk menghapus musyawarah ini.');
    }

    final counts = await OrphanProtectionService.getDependencyCountsByType(
      type: DependencyType.poll,
      parentId: pollId,
    );
    final totalVotes = counts['Suara (Vote)'] ?? 0;
    if (totalVotes > 0) {
      throw ServerFailure('Musyawarah masih memiliki data suara masuk ($totalVotes vote). Batalkan penghapusan.');
    }

    await _tables.deleteRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      rowId: pollId,
    );
  }

  @override
  Future<void> submitVote({
    required String pollId,
    required List<String> optionIds,
    required String userId,
    required String userName,
    required String userRole,
  }) async {
    final nowStr = DateTime.now().toUtc().toIso8601String();

    if (userId.isEmpty) {
      throw StateError('Sesi pengguna tidak tersedia.');
    }

    final existingVotes = await _tables.listRows(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPollVotes,
      queries: [
        Query.equal('poll_id', pollId),
        Query.equal('user_id', userId),
        Query.limit(1),
      ],
    );
    if (existingVotes.rows.isNotEmpty) {
      throw Exception('Anda sudah memberikan suara pada musyawarah ini.');
    }

    for (final optId in optionIds) {
      await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollVotes,
        rowId: ID.unique(),
        data: {
          'poll_id': pollId,
          'option_id': optId,
          'user_id': userId,
          'user_name': userName,
          'user_role': userRole,
          'voted_at': nowStr,
        },
      );

      final optDoc = await _tables.getRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollOptions,
        rowId: optId,
      );
      final currentCount = (optDoc.data['vote_count'] ?? 0) as int;
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollOptions,
        rowId: optId,
        data: {'vote_count': currentCount + 1, 'updated_at': nowStr},
      );
    }

    final pollDoc = await _tables.getRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      rowId: pollId,
    );
    final totalVotes = (pollDoc.data['total_votes'] ?? 0) as int;
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colPolls,
      rowId: pollId,
      data: {'total_votes': totalVotes + 1, 'updated_at': nowStr},
    );
  }
}
