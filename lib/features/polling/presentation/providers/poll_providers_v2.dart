// ============================================================================
// POLL PROVIDERS V2 — Riverpod State Notifier & Appwrite Realtime Integration
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../../services/appwrite_service.dart';
import '../../data/repositories/poll_repository_impl_v2.dart';
import '../../domain/entities/poll_entity_v2.dart';
import '../../domain/repositories/poll_repository_v2.dart';

final pollRepositoryV2Provider = Provider<PollRepositoryV2>((ref) {
  return PollRepositoryImplV2();
});

final pollNotifierV2Provider =
    StateNotifierProvider<PollNotifierV2, AsyncValue<List<PollEntityV2>>>(
        (ref) {
  final repo = ref.watch(pollRepositoryV2Provider);
  final currentUserId = ref.watch(authStateProvider).valueOrNull?.uid ?? '';
  return PollNotifierV2(repo, currentUserId);
});

class PollNotifierV2 extends StateNotifier<AsyncValue<List<PollEntityV2>>> {
  final PollRepositoryV2 _repository;
  final String _currentUserId;
  RealtimeSubscription? _realtimeSub;

  PollNotifierV2(this._repository, this._currentUserId)
      : super(const AsyncValue.loading()) {
    fetchPolls();
    _initRealtime();
  }

  Future<void> fetchPolls() async {
    if (_currentUserId.isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final polls = await _repository.getPolls(_currentUserId);
      state = AsyncValue.data(polls);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void _initRealtime() {
    try {
      final client = AppwriteService.client;
      final realtime = Realtime(client);

      // Subscribe to polls, poll_options, and poll_votes changes
      const dbId = '6b116764002795222b5a';
      _realtimeSub = realtime.subscribe([
        'databases.$dbId.collections.polls.documents',
        'databases.$dbId.collections.poll_options.documents',
        'databases.$dbId.collections.poll_votes.documents',
      ]);

      _realtimeSub!.stream.listen((event) {
        if (kDebugMode) {
          debugPrint('Appwrite Realtime Poll Event: ${event.events}');
        }
        fetchPolls(); // Auto refresh state on realtime event
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Appwrite Realtime init error: $e');
      }
    }
  }

  Future<bool> submitVote({
    required String pollId,
    required List<String> optionIds,
    required String userName,
    required String userRole,
  }) async {
    try {
      if (_currentUserId.isEmpty) {
        throw StateError('Sesi pengguna tidak tersedia.');
      }
      await _repository.submitVote(
        pollId: pollId,
        optionIds: optionIds,
        userId: _currentUserId,
        userName: userName,
        userRole: userRole,
      );
      await fetchPolls();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SubmitVote error: $e');
      }
      return false;
    }
  }

  Future<bool> createPoll(PollEntityV2 poll, List<String> optionTexts) async {
    try {
      await _repository.createPoll(poll, optionTexts);
      await fetchPolls();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CreatePoll error: $e');
      }
      return false;
    }
  }

  Future<bool> updatePoll(PollEntityV2 poll) async {
    try {
      await _repository.updatePoll(poll);
      await fetchPolls();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('UpdatePoll error: $e');
      }
      return false;
    }
  }

  Future<bool> deletePoll(String pollId, String userId, String userRole) async {
    try {
      await _repository.deletePoll(pollId, userId, userRole);
      await fetchPolls();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DeletePoll error: $e');
      }
      rethrow;
    }
  }

  @override
  void dispose() {
    _realtimeSub?.close();
    super.dispose();
  }
}

PollEntityV2? selectFeaturedActivePoll(Iterable<PollEntityV2> polls) {
  final activePolls = polls
      .where((poll) => poll.status == PollStatus.active)
      .toList()
    ..sort((a, b) => a.endDate.compareTo(b.endDate));
  return activePolls.isEmpty ? null : activePolls.first;
}

/// Featured active poll for the dashboard, prioritized by nearest end date.
final featuredPollProvider = Provider<PollEntityV2?>((ref) {
  final pollsAsync = ref.watch(pollNotifierV2Provider);
  return pollsAsync.maybeWhen(
    data: selectFeaturedActivePoll,
    orElse: () => null,
  );
});
