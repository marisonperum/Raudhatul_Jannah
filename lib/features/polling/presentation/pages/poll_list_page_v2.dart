// ============================================================================
// POLL LIST PAGE V2 — 2026 Premium Islamic Modern Musyawarah Jamaah
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../main.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/providers/auth_providers.dart';
import '../providers/poll_providers_v2.dart';
import '../widgets/poll_card_v2.dart';
import '../widgets/poll_skeleton_loader_v2.dart';
import 'poll_detail_page_v2.dart';
import 'poll_form_page.dart';

class PollListPageV2 extends ConsumerWidget {
  const PollListPageV2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pollsAsync = ref.watch(pollNotifierV2Provider);

    // Role check for CRUD: Pengurus, Ketua, Super Admin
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
      backgroundColor: isDark
          ? theme.colorScheme.surface
          : const Color(0xFFF9FAFB),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: isDark
            ? const Color(0xFF123D35)
            : theme.colorScheme.primary,
        foregroundColor: Colors.white,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          tooltip: 'Kembali',
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFE0C06F).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.how_to_vote_rounded,
                size: 16,
                color: Color(0xFFE8CD83),
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'Musyawarah Jamaah',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
        actions: canManage
            ? [
                IconButton(
                  icon: const Icon(Icons.add_circle_rounded,
                      size: 26, color: Color(0xFFE8CD83)),
                  tooltip: 'Buat Musyawarah Baru',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PollFormPageV2()),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ]
            : null,
      ),
      body: RefreshIndicator(
        color: theme.colorScheme.primary,
        onRefresh: () async {
          await ref.read(pollNotifierV2Provider.notifier).fetchPolls();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Islamic Hero Banner at the Top
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF0F362E), Color(0xFF0B6B5E)]
                        : const [Color(0xFF0B6B5E), Color(0xFF144D42)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0B6B5E).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: const Color(0xFFE0C06F).withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Stack(
                  children: [
                    // Islamic Geometric Circle Overlay
                    Positioned(
                      right: -36,
                      top: -36,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFE0C06F)
                                    .withValues(alpha: 0.15),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0C06F)
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE0C06F)
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 13,
                                    color: Color(0xFFE0C06F),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'FORUM MUSYAWARAH DIGITAL',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: const Color(0xFFE8CD83),
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'وَشَاوِرْهُمْ فِي الْأَمْرِ',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 20,
                            color: Color(0xFFF3E5AB),
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '"Dan bermusyawarahlah dengan mereka dalam urusan itu" (QS. Ali \'Imran: 159)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                            height: 1.3,
                          ),
                        ),
                        if (canManage) ...[
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFE0C06F),
                                    Color(0xFFC5A059),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFE0C06F)
                                        .withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const PollFormPageV2()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: const Color(0xFF0B2E26),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                  color: Color(0xFF0B2E26),
                                ),
                                label: const Text(
                                  'Buat Musyawarah Baru',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                    color: Color(0xFF0B2E26),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Polls List or Loading/Empty State
            SliverToBoxAdapter(
              child: pollsAsync.when(
                loading: () => const SizedBox(
                  height: 320,
                  child: PollSkeletonLoaderV2(),
                ),
                error: (err, stack) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 48,
                            color: theme.colorScheme.error),
                        const SizedBox(height: 16),
                        Text(
                          'Gagal memuat data musyawarah',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          err.toString(),
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () => ref
                              .read(pollNotifierV2Provider.notifier)
                              .fetchPolls(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (polls) {
                  if (polls.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 48),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    theme.colorScheme.primary
                                        .withValues(alpha: 0.12),
                                    const Color(0xFFE0C06F)
                                        .withValues(alpha: 0.1),
                                  ],
                                ),
                                border: Border.all(
                                  color: const Color(0xFFE0C06F)
                                      .withValues(alpha: 0.35),
                                  width: 1.2,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  '🕌',
                                  style: TextStyle(fontSize: 50),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Belum Ada Musyawarah Jamaah',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Musyawarah mufakat untuk keputusan umat dan jamaah akan segera diterbitkan di sini.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (canManage) ...[
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const PollFormPageV2()),
                                  );
                                },
                                icon: const Icon(
                                    Icons.add_circle_outline_rounded),
                                label: const Text('Buat Musyawarah Pertama'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: theme.colorScheme.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: polls.length,
                      itemBuilder: (context, index) {
                        final poll = polls[index];
                        // Staggered Entrance Animation
                        return TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: Duration(milliseconds: 350 + (index * 80)),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, (1 - value) * 24),
                              child: Opacity(
                                opacity: value,
                                child: child,
                              ),
                            );
                          },
                          child: PollCardV2(
                            poll: poll,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PollDetailPageV2(pollId: poll.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 32),
            ),
          ],
        ),
      ),
    );
  }
}
