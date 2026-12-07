// ============================================================================
// POLL REPOSITORY V2 INTERFACE
// ============================================================================
import '../entities/poll_entity_v2.dart';

abstract class PollRepositoryV2 {
  Future<List<PollEntityV2>> getPolls(String currentUserId);
  Future<PollEntityV2> getPollDetail(String pollId, String currentUserId);
  Future<void> createPoll(PollEntityV2 poll, List<String> optionTexts);
  Future<void> updatePoll(PollEntityV2 poll);
  Future<void> deletePoll(
      String pollId, String currentUserId, String currentUserRole);
  Future<void> submitVote({
    required String pollId,
    required List<String> optionIds,
    required String userId,
    required String userName,
    required String userRole,
  });
}
