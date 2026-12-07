import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'features/agenda/domain/entities/agenda_entity.dart';
import 'features/agenda/pages/agenda_form_page.dart';
import 'features/auth/domain/entities/user_entity.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/notifikasi/providers/notification_providers.dart';
import 'features/pengumuman/domain/entities/pengumuman_entity.dart';
import 'features/pengumuman/pages/pengumuman_form_page.dart';
import 'features/polling/presentation/pages/poll_list_page_v2.dart';
import 'services/fcm_service.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/back_exit_guard.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/pending_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/kas_donasi_screen.dart';
import 'screens/ketua_screen.dart';
import 'screens/manajemen_user_screen.dart';
import 'screens/super_admin_screen.dart';
import 'screens/kegiatan_screen.dart';
import 'screens/jamaah_screen.dart';

import 'screens/galeri_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/notifikasi_screen.dart';
import 'screens/pengumuman_screen.dart';
import 'screens/pengurus_screen.dart';
import 'screens/inventaris_screen.dart';
import 'screens/laporan_screen.dart';
import 'screens/pengaturan_screen.dart';
import 'screens/ustadz_screen.dart';
import 'screens/agenda_screen.dart';
import 'screens/struktur_screen.dart';
import 'screens/hadits_screen.dart';
import 'screens/notification_debug_screen.dart';
import 'screens/data_dependency_inspector_screen.dart';
import 'screens/perpustakaan_screen.dart';
import 'features/hadits/pages/hadits_form_page.dart';
import 'features/quran/pages/quran_home_page.dart';
import 'features/quran/pages/surah_detail_page.dart';
import 'features/quran/pages/tajwid_guide_page.dart';
import 'features/quran/pages/quran_about_page.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  // Pulihkan pilihan tema tersimpan (fallback: terang, sesuai perilaku lama).
  // try/catch untuk lingkungan tanpa LocalStorageService.init() (mis. test).
  String saved;
  try {
    saved = LocalStorageService.themeMode;
  } catch (_) {
    return ThemeMode.light;
  }
  switch (saved) {
    case 'dark':
      return ThemeMode.dark;
    case 'light':
      return ThemeMode.light;
    default:
      return ThemeMode.light;
  }
});
final activeRoleProvider = StateProvider<String>((ref) => 'Jamaah');

/// Container global agar handler FCM dapat mengakses provider.
final globalContainer = ProviderContainer();

/// Kunci navigator global untuk menampilkan snackbar dari handler FCM.
final routerKey = GlobalKey<NavigatorState>();

/// Handler pesan FCM saat aplikasi di background/terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Halaman awal: SEMUA peran mendarat di dashboard jamaah.
/// Akses area administrator lewat tombol "Mode Administrator"
/// di kartu profil dashboard (lihat adminHomeFor).
String roleHome(UserEntity user) => '/dashboard';

/// Halaman administrator sesuai role & kapabilitas user.
String adminHomeFor(UserEntity user) {
  switch (user.role) {
    case UserRole.superAdmin:
      return '/super-admin';
    case UserRole.ketua:
      return '/ketua';
    case UserRole.pengurus:
      return '/ketua';
    case UserRole.jamaah:
      return '/dashboard';
  }
}

/// Rute khusus panel administrasi dan peran yang boleh mengaksesnya.
/// Rute di luar peta ini terbuka untuk semua yang sudah login aktif.
const Map<String, Set<UserRole>> adminRoutes = {
  '/debug-notification': {UserRole.superAdmin},
  '/super-admin': {UserRole.superAdmin},
  '/ketua': {UserRole.ketua, UserRole.pengurus, UserRole.superAdmin},
  '/pengurus': {UserRole.pengurus, UserRole.ketua, UserRole.superAdmin},
  '/agenda': {UserRole.pengurus, UserRole.ketua, UserRole.superAdmin},
  '/inventaris': {UserRole.pengurus, UserRole.ketua, UserRole.superAdmin},
  '/manajemen-user': {
    UserRole.pengurus,
    UserRole.ketua,
    UserRole.superAdmin,
  },
  '/agenda-form': {UserRole.pengurus, UserRole.ketua, UserRole.superAdmin},
  '/pengumuman-form': {
    UserRole.pengurus,
    UserRole.ketua,
    UserRole.superAdmin,
  },
  '/hadits-form': {
    UserRole.pengurus,
    UserRole.ketua,
    UserRole.superAdmin,
  },
};

/// Apakah [user] boleh membuka rute [loc]? (guard deep link / URL langsung)
bool canAccessRoute(String loc, UserEntity user) {
  final allowed = adminRoutes[loc];
  if (allowed == null) return true;
  return allowed.contains(user.role);
}

final routerProvider = Provider<GoRouter>((ref) {
  // Pemicu evaluasi ulang redirect setiap state auth berubah.
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (previous, next) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: routerKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final loc = state.matchedLocation;
      const publicRoutes = {'/splash', '/onboarding', '/login', '/register'};
      final user = auth.valueOrNull;

      // Status sesi belum diketahui — biarkan splash menunggu.
      // Selama proses login/register, pengguna tetap di halaman publik
      // yang sedang dibuka (jangan dilempar ke splash lalu onboarding).
      if (auth.isLoading && user == null) {
        return publicRoutes.contains(loc) ? null : '/splash';
      }

      // Belum login: hanya route publik yang boleh diakses.
      if (user == null) {
        return publicRoutes.contains(loc) ? null : '/login';
      }

      // Sudah login tapi keanggotaan masih menunggu persetujuan.
      if (user.isPending) {
        return loc == '/pending' ? null : '/pending';
      }

      if (user.status == UserStatus.nonaktif) {
        // Akun dinonaktifkan — keluar ke login.
        return '/login';
      }

      // Guard panel administrasi per peran (deep link / URL langsung).
      if (!canAccessRoute(loc, user)) {
        return '/dashboard';
      }

      // Sudah aktif: route publik & pending diarahkan ke halaman role-nya.
      if (publicRoutes.contains(loc) || loc == '/pending') {
        return roleHome(user);
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          // Watch tema di sini (widget tree), bukan di ref routerProvider —
          // jika routerProvider ikut watch tema, ganti tema akan membangun
          // ulang seluruh GoRouter dan mereset navigasi.
          return Consumer(builder: (context, ref, _) {
            final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
            return LoginScreen(
              isDark: isDark,
              onToggleTheme: () {
                final current = ref.read(themeModeProvider);
                ref.read(themeModeProvider.notifier).state =
                    current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
              },
            );
          });
        },
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/pending',
        builder: (context, state) => const PendingScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const BackExitGuard(child: DashboardScreen()),
      ),
      GoRoute(
        path: '/kas-donasi',
        builder: (context, state) => const BackExitGuard(child: KasDonasiScreen()),
      ),
      GoRoute(
        path: '/ketua',
        builder: (context, state) => const BackExitGuard(child: KetuaScreen()),
      ),
      GoRoute(
        path: '/super-admin',
        builder: (context, state) => const BackExitGuard(child: SuperAdminScreen()),
      ),
      GoRoute(
        path: '/manajemen-user',
        builder: (context, state) =>
            const BackExitGuard(child: ManajemenUserScreen()),
      ),
      GoRoute(
        path: '/kegiatan',
        builder: (context, state) => const KegiatanScreen(),
      ),
      GoRoute(
        path: '/quran',
        builder: (context, state) => const QuranHomePage(),
      ),
      GoRoute(
        path: '/quran/surah',
        builder: (context, state) {
          final surahStr = state.uri.queryParameters['surah'];
          final juzStr = state.uri.queryParameters['juz'];
          final startStr = state.uri.queryParameters['start'] ?? '1';
          final endStr = state.uri.queryParameters['end'] ?? '0';
          return SurahDetailPage(
            surahNumber: surahStr != null ? int.tryParse(surahStr) : null,
            juzNumber: juzStr != null ? int.tryParse(juzStr) : null,
            initialVerse: int.tryParse(startStr) ?? 1,
            endVerse: int.tryParse(endStr) ?? 0,
          );
        },
      ),
      GoRoute(
        path: '/quran/tajwid-guide',
        builder: (context, state) => const TajwidGuidePage(),
      ),
      GoRoute(
        path: '/quran/about',
        builder: (context, state) => const QuranAboutPage(),
      ),
      GoRoute(
        path: '/jamaah',
        builder: (context, state) => const JamaahScreen(),
      ),
      GoRoute(
        path: '/galeri',
        builder: (context, state) => const GaleriScreen(),
      ),
      GoRoute(
        path: '/profil',
        builder: (context, state) => const ProfilScreen(),
      ),
      GoRoute(
        path: '/profil-saya',
        builder: (context, state) => const BackExitGuard(child: ProfilSayaScreen()),
      ),
      GoRoute(
        path: '/notifikasi',
        builder: (context, state) => const NotifikasiScreen(),
      ),
      GoRoute(
        path: '/pengumuman',
        builder: (context, state) => const PengumumanScreen(),
      ),
      GoRoute(
        path: '/pengurus',
        builder: (context, state) => const PengurusScreen(),
      ),
      GoRoute(
        path: '/inventaris',
        builder: (context, state) => const InventarisScreen(),
      ),
      GoRoute(
        path: '/laporan',
        builder: (context, state) => const LaporanScreen(),
      ),
      GoRoute(
        path: '/pengaturan',
        builder: (context, state) => const PengaturanScreen(),
      ),
      GoRoute(
        path: '/ustadz',
        builder: (context, state) => const UstadzScreen(),
      ),
      GoRoute(
        path: '/agenda',
        builder: (context, state) => const AgendaScreen(),
      ),
      GoRoute(
        path: '/struktur',
        builder: (context, state) => const StrukturScreen(),
      ),
      GoRoute(
        path: '/agenda-form',
        builder: (context, state) => AgendaFormPage(
          event: state.extra as AgendaEvent?,
        ),
      ),
      GoRoute(
        path: '/pengumuman-form',
        builder: (context, state) => PengumumanFormPage(
          item: state.extra as PengumumanItem?,
        ),
      ),
      GoRoute(
        path: '/hadits',
        builder: (context, state) => const HaditsScreen(),
      ),
      GoRoute(
        path: '/hadits-form',
        builder: (context, state) => const HaditsFormPage(),
      ),
      GoRoute(
        path: '/debug-notification',
        builder: (context, state) => const BackExitGuard(child: NotificationDebugScreen()),
      ),
      GoRoute(
        path: '/dependency-inspector',
        builder: (context, state) => const BackExitGuard(child: DataDependencyInspectorScreen()),
      ),
      GoRoute(
        path: '/polling',
        builder: (context, state) => const PollListPageV2(),
      ),
      GoRoute(
        path: '/perpustakaan',
        builder: (context, state) => const PerpustakaanScreen(),
      ),
    ],
  );
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await LocalStorageService.init();

  // Handler pesan FCM saat aplikasi di background/terminated.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Listener FCM saat aplikasi di foreground: tampilkan snackbar banner islami
  // dan segarkan inbox notifikasi.
  FirebaseMessaging.onMessage.listen((message) {
    final notification = message.notification;
    final context = routerKey.currentContext;
    if (notification != null && context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.title ?? 'Notifikasi Majelis',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white),
              ),
              if (notification.body?.isNotEmpty == true)
                Text(
                  notification.body!,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
                ),
            ],
          ),
          backgroundColor: AppColors.emeraldDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          action: SnackBarAction(
            label: 'Buka',
            textColor: AppColors.goldLuxury,
            onPressed: () => GoRouter.of(context).push('/notifikasi'),
          ),
        ),
      );
    }
    globalContainer.invalidate(notificationsProvider);
    globalContainer.invalidate(unreadNotificationsCountProvider);
  });

  runApp(
    UncontrolledProviderScope(
      container: globalContainer,
      child: const RaudhatulJannahApp(),
    ),
  );
}

class RaudhatulJannahApp extends ConsumerStatefulWidget {
  const RaudhatulJannahApp({super.key});

  @override
  ConsumerState<RaudhatulJannahApp> createState() => _RaudhatulJannahAppState();
}

class _RaudhatulJannahAppState extends ConsumerState<RaudhatulJannahApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Saat aplikasi kembali aktif, segarkan profil sesi agar perubahan
    // peran/status dari manajemen user (perangkat mana pun) langsung berlaku.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final auth = ref.read(authStateProvider);
        if (auth.hasValue && auth.valueOrNull != null) {
          ref.read(authStateProvider.notifier).refreshProfile();
        }
      },
    );

    // Mendaftarkan handler ketukan notifikasi (background & terminated)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FcmService.setupNotificationClickHandlers((message) {
        final context = routerKey.currentContext;
        if (context != null && context.mounted) {
          GoRouter.of(context).push('/notifikasi');
        }
      });
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    // Simpan pilihan tema agar bertahan setelah aplikasi ditutup.
    ref.listen(themeModeProvider, (previous, next) {
      LocalStorageService.setThemeMode(next.name);
    });

    return MaterialApp.router(
      title: "Raudhatul Jannah",
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
