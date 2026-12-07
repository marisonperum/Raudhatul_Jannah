import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/polling/presentation/pages/poll_detail_page_v2.dart';
import '../../features/polling/presentation/providers/poll_providers_v2.dart';

class DashboardFeaturedPollSection extends ConsumerWidget {
  const DashboardFeaturedPollSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poll = ref.watch(featuredPollProvider);
    if (poll == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PollDetailPageV2(pollId: poll.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(17, 16, 17, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary,
                    colors.primary.withValues(alpha: 0.84),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -24,
                    top: -34,
                    child: Icon(
                      Icons.mosque_rounded,
                      size: 112,
                      color: colors.onPrimary.withValues(alpha: 0.07),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: colors.onPrimary.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              Icons.how_to_vote_rounded,
                              color: colors.onPrimary,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'MUSYAWARAH SEDANG AKTIF',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onPrimary.withValues(alpha: 0.92),
                                letterSpacing: 0.75,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_outward_rounded,
                            color: Color(0xFFE8CD83),
                            size: 18,
                          ),
                        ],
                      ),
                      const SizedBox(height: 17),
                      Text(
                        poll.displayTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimary,
                          fontSize: 19,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        poll.displayDescription,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.78),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
              child: Row(
                children: [
                  Icon(Icons.schedule_rounded,
                      size: 16, color: colors.tertiary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      poll.countdownText.replaceAll('⏳ ', ''),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.tertiary,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.groups_rounded, size: 16, color: colors.primary),
                  const SizedBox(width: 5),
                  Text(
                    '${poll.totalVotes} suara',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'Ikut',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.arrow_forward_rounded,
                      size: 16, color: colors.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
