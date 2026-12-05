// ============================================================================
// HADITS PROVIDERS — Riverpod state management
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/hadits_repository_impl.dart';
import '../domain/entities/hadits_entity.dart';

final haditsRepositoryProvider = Provider<HaditsRepositoryImpl>((ref) {
  return HaditsRepositoryImpl();
});

/// Async notifier/provider untuk memuat daftar hadits dari Appwrite.
final haditsListProvider =
    FutureProvider.autoDispose<List<HaditsItem>>((ref) async {
  return ref.watch(haditsRepositoryProvider).getHaditsList();
});
