import 'package:flutter/material.dart';

import '../../domain/entities/poll_entity_v2.dart';

class PollStatsV2 extends StatelessWidget {
  final PollEntityV2 poll;

  const PollStatsV2({super.key, required this.poll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sortedOptions = List<PollOptionV2>.from(poll.options)
      ..sort((a, b) => b.voteCount.compareTo(a.voteCount));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.primary.withValues(alpha: 0.14),
                const Color(0xFFE0C06F).withValues(alpha: 0.12),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE0C06F).withValues(alpha: 0.35), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.groups_rounded, color: colors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Partisipasi Jamaah',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${poll.participationPercentage.toStringAsFixed(0)}% berpartisipasi',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      icon: Icons.groups_rounded,
                      value: '${poll.totalActiveJamaah}',
                      label: 'Jamaah aktif',
                    ),
                  ),
                  _StatDivider(color: colors.outlineVariant),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.how_to_vote_rounded,
                      value: '${poll.totalVotes}',
                      label: 'Sudah memilih',
                    ),
                  ),
                  _StatDivider(color: colors.outlineVariant),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.pending_actions_rounded,
                      value: '${poll.notVotedJamaahCount}',
                      label: 'Belum memilih',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Hasil Musyawarah',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ringkasan suara yang telah diberikan',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        ...sortedOptions.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          final percentage = poll.totalVotes > 0
              ? (option.voteCount / poll.totalVotes).clamp(0.0, 1.0)
              : 0.0;
          final isUserChoice = poll.userVotedOptionIds.contains(option.id);
          final rankColor = index == 0 ? colors.tertiary : colors.primary;

          return Card(
            elevation: isUserChoice || index == 0 ? 3 : 1,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: isUserChoice 
                    ? colors.primary 
                    : index == 0 
                        ? const Color(0xFFE0C06F).withValues(alpha: 0.7)
                        : colors.outlineVariant,
                width: isUserChoice ? 1.8 : index == 0 ? 1.5 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: rankColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: rankColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          index == 0 ? '✨ Peringkat Utama' : 'Peringkat ${index + 1}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: rankColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          option.optionText,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(percentage * 100).toStringAsFixed(1)}%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${option.voteCount} suara',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: percentage,
                      minHeight: 8,
                      backgroundColor: colors.primary.withValues(alpha: 0.1),
                      color: index == 0 ? const Color(0xFFE0C06F) : colors.primary,
                    ),
                  ),
                  if (isUserChoice) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 16, color: colors.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Pilihan Anda',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  final Color color;

  const _StatDivider({required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(height: 42, width: 1, color: color);
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(height: 7),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
