// ============================================================================
// PROVIDERS — pendaftaran kehadiran kegiatan
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/user_entity.dart';
import '../../auth/providers/auth_providers.dart';
import '../../kas/providers/kas_providers.dart' show creatorTeamsFor;
import '../data/repositories/event_registration_repository_impl.dart';
import '../domain/entities/event_registration_entity.dart';
import '../domain/repositories/event_registration_repository.dart';

final eventRegistrationRepositoryProvider = Provider<EventRegistrationRepository>((ref) {
  return EventRegistrationRepositoryImpl();
});

/// Pendaftaran milik pengguna yang sedang login, dipetakan per eventId —
/// dipakai layar Kegiatan untuk menandai tombol "Terdaftar".
/// Map kosong bila belum login.
final myEventRegistrationsProvider =
    FutureProvider.autoDispose<Map<String, EventRegistration>>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const {};
  final list =
      await ref.watch(eventRegistrationRepositoryProvider).listByUser(user.uid);
  return {for (final r in list) r.eventId: r};
});

/// Mendaftarkan pengguna yang sedang login ke [eventId].
Future<void> registerToEvent(WidgetRef ref, String eventId) async {
  final user = ref.read(authStateProvider).valueOrNull;
  if (user == null) throw StateError('Belum login');
  await ref.read(eventRegistrationRepositoryProvider).register(
        eventId: eventId,
        userId: user.uid,
        userName: user.name,
        creatorTeams: creatorTeamsFor(user),
      );
  ref.invalidate(myEventRegistrationsProvider);
}

/// Membatalkan pendaftaran [registrationId] milik pengguna yang login.
Future<void> cancelEventRegistration(WidgetRef ref, String registrationId) async {
  await ref.read(eventRegistrationRepositoryProvider).cancel(registrationId);
  ref.invalidate(myEventRegistrationsProvider);
}

/// Dipakai tombol daftar di layar kegiatan: bila belum login, arahkan masuk.
bool canRegister(UserEntity? user) => user != null && user.status == UserStatus.aktif;
