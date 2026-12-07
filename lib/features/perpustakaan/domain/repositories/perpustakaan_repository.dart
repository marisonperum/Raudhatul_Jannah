// ============================================================================
// PERPUSTAKAAN REPOSITORY INTERFACE
// ============================================================================

import '../entities/perpustakaan_entity.dart';

abstract class PerpustakaanRepository {
  /// Ambil seluruh koleksi kitab (Appwrite + Local Pre-seeded Kitab)
  Future<List<PdfBookEntity>> getBooks({String? category});

  /// Unggah kitab PDF baru ke Appwrite Storage & Database (Pengurus / Ketua / Super Admin)
  Future<PdfBookEntity> uploadBook({
    required String title,
    required String arabicTitle,
    required String category,
    required String description,
    required String filePath,
    required String createdBy,
  });

  /// Update metadata kitab PDF
  Future<void> updateBook({
    required String id,
    required String title,
    required String arabicTitle,
    required String category,
    required String description,
  });

  /// Hapus kitab PDF (bersihkan database row & Appwrite Storage File)
  Future<void> deleteBook({
    required String id,
    required String fileId,
  });
}
