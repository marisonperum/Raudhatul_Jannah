// ============================================================================
// PERPUSTAKAAN PROVIDERS — Riverpod State Management
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/perpustakaan_repository_impl.dart';
import '../domain/entities/perpustakaan_entity.dart';
import '../domain/repositories/perpustakaan_repository.dart';

final perpustakaanRepositoryProvider = Provider<PerpustakaanRepository>((ref) {
  return PerpustakaanRepositoryImpl();
});

final selectedBookCategoryProvider = StateProvider<String>((ref) => 'semua');
final bookSearchQueryProvider = StateProvider<String>((ref) => '');

final perpustakaanBooksProvider = FutureProvider<List<PdfBookEntity>>((ref) async {
  final repo = ref.watch(perpustakaanRepositoryProvider);
  final category = ref.watch(selectedBookCategoryProvider);
  final searchQuery = ref.watch(bookSearchQueryProvider).trim().toLowerCase();

  final books = await repo.getBooks(category: category);

  if (searchQuery.isEmpty) return books;

  return books.where((b) {
    final titleMatch = b.title.toLowerCase().contains(searchQuery);
    final arabicMatch = b.arabicTitle.toLowerCase().contains(searchQuery);
    final descMatch = b.description.toLowerCase().contains(searchQuery);
    return titleMatch || arabicMatch || descMatch;
  }).toList();
});
