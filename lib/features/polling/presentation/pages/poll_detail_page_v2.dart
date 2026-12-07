// ============================================================================
// POLL DETAIL PAGE V2 — Detail Polling, Hero Header, Voting & Results
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../main.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../domain/entities/poll_entity_v2.dart';
import '../providers/poll_providers_v2.dart';
import '../widgets/poll_option_card_v2.dart';
import '../widgets/poll_stats_v2.dart';
import 'poll_form_page.dart';

class PollDetailPageV2 extends ConsumerStatefulWidget {
  final String pollId;

  const PollDetailPageV2({super.key, required this.pollId});

  @override
  ConsumerState<PollDetailPageV2> createState() => _PollDetailPageV2State();
}

class _PollDetailPageV2State extends ConsumerState<PollDetailPageV2> {
  final List<String> _selectedOptionIds = [];
  bool _isSubmitting = false;
  bool _showSuccessOverlay = false;

  void _handleVote(PollEntityV2 poll) async {
    if (_selectedOptionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih minimal satu opsi musyawarah.'),
        ),
      );
      return;
    }

    if (!poll.allowMultipleChoice && _selectedOptionIds.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Musyawarah ini hanya memperbolehkan memilih 1 opsi.'),
        ),
      );
      return;
    }

    if (poll.hasVoted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda sudah memberikan suara pada musyawarah ini.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final authUser = ref.read(authStateProvider).valueOrNull;
    if (authUser == null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan masuk kembali untuk memberikan suara.'),
        ),
      );
      return;
    }
    final userName = authUser.name;
    final userRole = authUser.role.name;

    final success = await ref.read(pollNotifierV2Provider.notifier).submitVote(
          pollId: poll.id,
          optionIds: _selectedOptionIds,
          userName: userName,
          userRole: userRole,
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      setState(() => _showSuccessOverlay = true);
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _showSuccessOverlay = false);
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Gagal mengirim suara. Anda mungkin sudah pernah voting.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pollsAsync = ref.watch(pollNotifierV2Provider);

    // Role check for CRUD actions
    final role = ref.watch(activeRoleProvider);
    final authUser = ref.watch(authStateProvider).valueOrNull;
    final isAuthAdmin = authUser != null &&
        (authUser.role == UserRole.pengurus ||
            authUser.role == UserRole.ketua ||
            authUser.role == UserRole.superAdmin);
    final canManage = isAuthAdmin ||
        role == 'Pengurus' ||
        role == 'Sekretaris' ||
        role == 'Bendahara' ||
        role == 'Ketua' ||
        role == 'Super Admin';

    return Scaffold(
      body: pollsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Terjadi kesalahan: $err',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (polls) {
          final pollIndex = polls.indexWhere((p) => p.id == widget.pollId);
          if (pollIndex == -1) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Musyawarah ini sudah tidak tersedia.'),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.maybePop(context),
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              ),
            );
          }
          final poll = polls[pollIndex];

          final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
          final startDateStr = dateFormat.format(poll.startDate);
          final endDateStr = dateFormat.format(poll.endDate);
          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // App Bar & Hero Header Islami
                  SliverAppBar(
                    expandedHeight: 155,
                    pinned: true,
                    automaticallyImplyLeading: true,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    title: Text(
                      poll.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    actions: canManage
                        ? [
                            IconButton(
                              icon: const Icon(Icons.edit_rounded, size: 22, color: Colors.white),
                              tooltip: 'Edit Musyawarah',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                    PollFormPageV2(pollToEdit: poll),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFE8CD83),
                                size: 22,
                              ),
                              tooltip: 'Hapus Musyawarah',
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Hapus Musyawarah?'),
                                    content: Text(
                                        'Apakah Anda yakin ingin menghapus "${poll.title}"?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text('Batal')),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(context)
                                              .colorScheme
                                              .error,
                                          foregroundColor: Theme.of(context)
                                              .colorScheme
                                              .onError,
                                        ),
                                        child: const Text('Hapus',
                                            style:
                                                TextStyle(color: Colors.white)),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  if (!context.mounted) return;
                                  final authUser =
                                      ref.read(authStateProvider).valueOrNull;
                                  if (authUser == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Sesi pengguna tidak tersedia. Silakan masuk kembali.'),
                                      ),
                                    );
                                    return;
                                  }
                                  final userId = authUser.uid;
                                  final userRole = authUser.role.name;

                                  try {
                                    await ref
                                        .read(pollNotifierV2Provider.notifier)
                                        .deletePoll(
                                          poll.id,
                                          userId,
                                          userRole,
                                        );
                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Musyawarah berhasil dihapus.')),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(e
                                              .toString()
                                              .replaceAll('Exception: ', ''))),
                                    );
                                  }
                                }
                              },
                            ),
                            const SizedBox(width: 4),
                          ]
                        : null,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? const [Color(0xFF123D35), Color(0xFF0B6B5E)]
                                : const [
                                    Color(0xFF0B6B5E),
                                    Color(0xFF16483F),
                                  ],
                          ),
                          border: Border(
                            bottom: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .tertiary
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -48,
                              top: 16,
                              child: Container(
                                width: 190,
                                height: 190,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: Container(
                                    width: 142,
                                    height: 142,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFE0C06F)
                                            .withValues(alpha: 0.16),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 60, 20, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0C06F)
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFFE0C06F)
                                            .withValues(alpha: 0.34),
                                      ),
                                    ),
                                    child: const Text(
                                      '✦  MUSYAWARAH JAMAAH',
                                      style: TextStyle(
                                        color: Color(0xFFE8CD83),
                                        fontSize: 10,
                                        letterSpacing: 1,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    poll.displayTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontSize: 20,
                                          height: 1.15,
                                        ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        poll.status == PollStatus.active
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.schedule_rounded,
                                        color: const Color(0xFFE8CD83),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          poll.status == PollStatus.active
                                              ? 'Berlangsung · ${poll.countdownText.replaceAll('⏳ ', '')}'
                                              : poll.status.label,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Body Content
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Islamic Quote Banner Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Theme.of(context).colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.08),
                                  const Color(0xFFE0C06F).withValues(alpha: isDark ? 0.2 : 0.12),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFE0C06F).withValues(alpha: 0.35),
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'وَشَاوِرْهُمْ فِي الْأَمْرِ',
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 22,
                                    height: 1.2,
                                    color: isDark ? const Color(0xFFF3E5AB) : Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '"Dan bermusyawarahlah dengan mereka dalam urusan itu"\n(QS. Ali \'Imran: 159)',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                        color: isDark ? Colors.white70 : Colors.grey[800],
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Status & Date info card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: isDark ? 0.08 : 0.04),
                                  blurRadius: 18,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.event_available_rounded,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'PERIODE MUSYAWARAH',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              letterSpacing: 0.7,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$startDateStr s.d $endDateStr',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    poll.status.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Creator info badge
                          Row(
                            children: [
                              Icon(Icons.person_outline_rounded,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Dibuat oleh ${poll.createdByName} · ${poll.creatorRole}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (poll.isAnonymous) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .tertiary
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '🔒 Rahasia',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .tertiary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 14),
                          Card(
                            margin: EdgeInsets.zero,
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLowest,
                            child: Padding(
                              padding: const EdgeInsets.all(17),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 16,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .tertiary,
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        'TENTANG MUSYAWARAH',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              letterSpacing: 0.8,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    poll.displayDescription,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(height: 1.55),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Divider(height: 1),
                          const SizedBox(height: 24),

                          // Conditional View: Voting Options OR Results Stats
                          if (poll.hasVoted ||
                              poll.status == PollStatus.closed) ...[
                            PollStatsV2(poll: poll),
                          ] else if (poll.status == PollStatus.scheduled) ...[
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    Icon(Icons.hourglass_empty_rounded,
                                        size: 48,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .tertiary),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Musyawarah belum dimulai',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      poll.countdownText,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .tertiary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ] else ...[
                            // Active -> Show Voting Options
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pilih Opsi Musyawarah:',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                if (poll.allowMultipleChoice)
                                  Text(
                                    '(Bisa pilih > 1)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...poll.options.map((option) {
                              final isSelected =
                                  _selectedOptionIds.contains(option.id);
                              return PollOptionCardV2(
                                option: option,
                                isSelected: isSelected,
                                allowMultiple: poll.allowMultipleChoice,
                                onTap: () {
                                  setState(() {
                                    if (poll.allowMultipleChoice) {
                                      if (isSelected) {
                                        _selectedOptionIds.remove(option.id);
                                      } else {
                                        _selectedOptionIds.add(option.id);
                                      }
                                    } else {
                                      _selectedOptionIds.clear();
                                      _selectedOptionIds.add(option.id);
                                    }
                                  });
                                },
                              );
                            }),
                            const SizedBox(height: 32),
                            // Submit Vote Button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _handleVote(poll),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.how_to_vote_rounded,
                                              size: 20),
                                          SizedBox(width: 10),
                                          Text(
                                            'Kirim Suara Musyawarah',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Success Animation Overlay (Max 2 seconds)
              if (_showSuccessOverlay)
                Container(
                  color: Colors.black.withOpacity(0.6),
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.5, end: 1.0),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: child,
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.2),
                              blurRadius: 24,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 48,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              '✨ Jazakumullahu Khairan',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Partisipasi Anda telah tercatat dalam musyawarah jamaah.',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.grey[300]
                                    : Colors.grey[700],
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
