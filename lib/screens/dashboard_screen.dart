import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/agenda/providers/kegiatan_kajian_providers.dart';
import '../features/agenda/providers/agenda_providers.dart' show canManageContent;
import '../features/auth/providers/auth_providers.dart';
import '../features/beranda/providers/beranda_providers.dart';
import '../features/donasi/providers/donasi_providers.dart';
import '../features/galeri/providers/galeri_providers.dart';
import '../features/jamaah/providers/jamaah_providers.dart';
import '../features/kas/providers/kas_providers.dart' hide cashSummaryProvider;
import '../features/manajemen_user/providers/manajemen_user_providers.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'dashboard/dashboard_agenda_terdekat.dart';
import 'dashboard/dashboard_galeri_section.dart';
import 'dashboard/dashboard_hadits_card.dart';
import 'dashboard/dashboard_header.dart';
import 'dashboard/dashboard_kajian_section.dart';
import 'dashboard/dashboard_kas_donasi_section.dart';
import 'dashboard/dashboard_pending_tasks_section.dart';
import 'dashboard/dashboard_pengumuman_section.dart';
import 'dashboard/dashboard_quick_menu.dart';

/// Komposer halaman dashboard: mengambil data dari provider lalu
/// meneruskannya ke widget section di folder `dashboard/`.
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
    // Kartu agenda terdekat: pengurus ke atas dibawa ke panel kelola,
    // jamaah dan pengunjung publik ke daftar kegiatan.
    final agendaRoute = canManage
        ? '/agenda'
        : '/kegiatan';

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
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==============================================================
              // SECTION 1: HEADER ISLAMI PREMIUM
              // ==============================================================
              const DashboardHeader(),

              // Content Body Padding
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ========================================================
                    // SECTION 0: TUGAS PENDING PENGURUS (Kartu Alert Verifikasi)
                    // ========================================================
                    const DashboardPendingTasksSection(),

                    // ========================================================
                    // SECTION 2: KAS & DONASI (Di atas menu)
                    // ========================================================
                    DashboardKasDonasiSection(
                      cash: cash,
                      donation: donation,
                    ),
                    const SizedBox(height: 20),

                    // ========================================================
                    // SECTION 3: AGENDA TERDEKAT (Di atas menu)
                    // ========================================================
                    DashboardAgendaTerdekat(
                      event: nearestEvent,
                      openRoute: agendaRoute,
                    ),
                    const SizedBox(height: 20),

                    // ========================================================
                    // SECTION 4: QUICK ACTION TERPENTING (6 Menu Utama)
                    // ========================================================
                    const DashboardQuickMenu(),
                    const SizedBox(height: 20),

                    // ========================================================
                    // SECTION 5: PENGUMUMAN PENTING (Maksimal 3)
                    // ========================================================
                    DashboardPengumumanSection(announcements: announcements),
                    const SizedBox(height: 20),

                    // ========================================================
                    // SECTION 6: KAJIAN DIGITAL TERBARU (Video, Audio, PDF)
                    // ========================================================
                    const DashboardKajianSection(),
                    const SizedBox(height: 20),

                    // ========================================================
                    // SECTION 7: GALERI KEGIATAN TERBARU (Preview 3-5 Foto)
                    // ========================================================
                    const DashboardGaleriSection(),
                    const SizedBox(height: 24),

                    // ========================================================
                    // SECTION 9: HADITS HARIAN (Footer Card Islami Elegan)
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
