import 'package:flutter_test/flutter_test.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/polling/domain/entities/poll_entity_v2.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/polling/presentation/providers/poll_providers_v2.dart';

void main() {
  group('selectFeaturedActivePoll', () {
    test('replaces incomplete legacy poll copy with readable presentation text',
        () {
      final poll = _poll(
        id: 'legacy',
        startDate: DateTime.now().subtract(const Duration(hours: 1)),
        endDate: DateTime.now().add(const Duration(days: 1)),
      ).copyWith(title: 'a', description: 'a');

      expect(poll.displayTitle, 'Musyawarah Jamaah');
      expect(
        poll.displayDescription,
        'Silakan sampaikan pilihan dan pandangan Anda dalam musyawarah ini.',
      );
    });

    test('returns null when no poll is active', () {
      final now = DateTime.now();

      expect(
        selectFeaturedActivePoll([
          _poll(
            id: 'scheduled',
            startDate: now.add(const Duration(hours: 1)),
            endDate: now.add(const Duration(days: 1)),
          ),
          _poll(
            id: 'closed',
            startDate: now.subtract(const Duration(days: 2)),
            endDate: now.subtract(const Duration(hours: 1)),
          ),
        ]),
        isNull,
      );
    });

    test('shows the active poll that closes soonest', () {
      final now = DateTime.now();

      final featured = selectFeaturedActivePoll([
        _poll(
          id: 'later',
          startDate: now.subtract(const Duration(hours: 1)),
          endDate: now.add(const Duration(days: 2)),
        ),
        _poll(
          id: 'soonest',
          startDate: now.subtract(const Duration(hours: 1)),
          endDate: now.add(const Duration(hours: 2)),
        ),
      ]);

      expect(featured?.id, 'soonest');
    });
  });
}

PollEntityV2 _poll({
  required String id,
  required DateTime startDate,
  required DateTime endDate,
}) {
  final now = DateTime.now();
  return PollEntityV2(
    id: id,
    title: id,
    description: '',
    startDate: startDate,
    endDate: endDate,
    isAnonymous: false,
    allowMultipleChoice: false,
    totalVotes: 0,
    createdBy: 'user',
    createdByName: 'User',
    creatorRole: 'Pengurus',
    options: const [],
    userVotedOptionIds: const [],
    createdAt: now,
    updatedAt: now,
  );
}
