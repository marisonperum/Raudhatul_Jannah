import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../features/agenda/providers/agenda_providers.dart'
    show canManageContent;
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart';
import '../features/donasi/providers/donasi_providers.dart';
import '../features/galeri/providers/galeri_providers.dart';
import '../features/jamaah/providers/jamaah_providers.dart';
import '../features/kas/providers/kas_providers.dart' hide cashSummaryProvider;
import '../features/manajemen_user/providers/manajemen_user_providers.dart';
import '../features/polling/presentation/providers/poll_providers_v2.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'dashboard/dashboard_agenda_terdekat.dart';
import 'dashboard/dashboard_galeri_section.dart';
import 'dashboard/dashboard_hadits_card.dart';
import 'dashboard/dashboard_header.dart';
import 'dashboard/dashboard_kajian_section.dart';
import 'dashboard/dashboard_kas_donasi_section.dart';
import 'dashboard/dashboard_pending_tasks_section.dart';
import 'dashboard/dashboard_featured_poll_section.dart';
import 'dashboard/dashboard_pengumuman_section.dart';
import 'dashboard/dashboard_prayer_times_card.dart';
import 'dashboard/dashboard_quick_menu.dart';
import 'dashboard/dashboard_struktur_section.dart';

/// Komposer halaman dashboard: Mengatur urutan prioritas konten dan penempatan akses cepat di bawah jadwal sholat
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final canManage = canManageContent(user);
    if (canManage) {
      ref.watch(userListProvider);
      ref.watch(cashListProvider);
      ref.watch(donationsByProgramProvider(''));
    }

    final nearestEvent = ref.watch(nearestEventProvider).valueOrNull;
    final announcements =
        ref.watch(latestAnnouncementsProvider).valueOrNull ?? const [];
    final donation = ref.watch(activeDonationProgramProvider).valueOrNull;
    final cash = ref.watch(cashSummaryProvider).valueOrNull;
    final agendaRoute = canManage ? '/agenda' : '/kegiatan';

    return Scaffold(
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(nearestEventProvider);
          ref.invalidate(latestAnnouncementsProvider);
          ref.invalidate(activeDonationProgramProvider);
          ref.invalidate(cashSummaryProvider);
          ref.invalidate(majelisProfileProvider);
          ref.invalidate(kajianListProvider);
          ref.invalidate(kegiatanListProvider);
          ref.invalidate(jamaahListProvider);
          ref.invalidate(galleryListProvider);
          if (canManage) {
            ref.invalidate(userListProvider);
            ref.invalidate(cashListProvider);
            ref.invalidate(donationsByProgramProvider(''));
          }
          await ref.read(pollNotifierV2Provider.notifier).fetchPolls();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==============================================================
              // HEADER ISLAMI PREMIUM (Greeting & User Role)
              // ==============================================================
              const DashboardHeader(),

              // Content Body Padding (Priority Ordered)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ========================================================
                    // 1. JADWAL SHOLAT CARD (Top Priority)
                    // ========================================================
                    const DashboardPrayerTimesCard(),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 2. AKSES CEPAT HARIAN (Dipindah tepat di bawah jadwal sholat)
                    // ========================================================
                    const DashboardQuickMenu(),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 3. KARTU VERIFIKASI PENGURUS (Compact Pending Tasks)
                    // ========================================================
                    const DashboardPendingTasksSection(),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 4. MUSYAWARAH AKTIF (Featured Poll)
                    // ========================================================
                    const DashboardFeaturedPollSection(),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 5. AGENDA TERDEKAT
                    // ========================================================
                    DashboardAgendaTerdekat(
                      event: nearestEvent,
                      openRoute: agendaRoute,
                    ),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 6. PENGUMUMAN PENTING
                    // ========================================================
                    DashboardPengumumanSection(announcements: announcements),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 7. KAJIAN TERBARU (Video, Audio, PDF)
                    // ========================================================
                    const DashboardKajianSection(),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 8. DONASI & INFAQ
                    // ========================================================
                    DashboardKasDonasiSection(
                      cash: cash,
                      donation: donation,
                    ),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 9. STRUKTUR PIMPINAN MAJELIS
                    // ========================================================
                    const DashboardStrukturSection(),
                    const SizedBox(height: 14),

                    // ========================================================
                    // 10. GALERI KEGIATAN
                    // ========================================================
                    const DashboardGaleriSection(),
                    const SizedBox(height: 18),

                    // ========================================================
                    // HADITS HARIAN (Hero Footer Card with Favorite & Share)
                    // ========================================================
                    const DashboardHaditsCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
