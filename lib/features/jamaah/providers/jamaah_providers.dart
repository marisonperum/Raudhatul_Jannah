// ============================================================================
// PROVIDERS — jamaah (read-only)
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/jamaah_repository_impl.dart';
import '../domain/entities/jamaah_member_entity.dart';
import '../domain/repositories/jamaah_repository.dart';

final jamaahRepositoryProvider = Provider<JamaahRepository>((ref) {
  return JamaahRepositoryImpl();
});

final jamaahListProvider =
    FutureProvider.autoDispose<List<JamaahMember>>((ref) {
  return ref.watch(jamaahRepositoryProvider).listJamaah();
});
