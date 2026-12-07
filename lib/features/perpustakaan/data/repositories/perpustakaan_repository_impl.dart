// ============================================================================
// PERPUSTAKAAN REPOSITORY IMPLEMENTATION — Appwrite Storage + TablesDB + Assets
// ============================================================================
import 'dart:io';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/perpustakaan_entity.dart';
import '../../domain/repositories/perpustakaan_repository.dart';

class PerpustakaanRepositoryImpl implements PerpustakaanRepository {
  final TablesDB _tables;
  final Storage _storage;

  PerpustakaanRepositoryImpl({TablesDB? tables, Storage? storage})
      : _tables = tables ?? TablesDB(AppwriteService.client),
        _storage = storage ?? Storage(AppwriteService.client);

  static final List<PdfBookEntity> _preseededBooks = [
    PdfBookEntity(
      id: 'preseeded_maulid_diba',
      title: 'Maulid Diba',
      arabicTitle: 'مولد الديبعي',
      category: 'maulid',
      assetPath: 'assets/pdfs/maulid_diba.pdf',
      description: 'Kitab Maulid Ad-Diba\'i karangan Al-Imam Wajihuddin Abdurrahman Ad-Diba\'i.',
      createdAt: DateTime(2025, 1, 1),
    ),
    PdfBookEntity(
      id: 'preseeded_yasin_tahlil',
      title: 'Surah Yasin & Tahlil',
      arabicTitle: 'يس والتهليل',
      category: 'yasin_tahlil',
      assetPath: 'assets/pdfs/yasin_tahlil.pdf',
      description: 'Bacaan Surah Yasin, Doa Tahlil, dan Istighosah lengkap untuk amalan warga.',
      createdAt: DateTime(2025, 1, 1),
    ),
    PdfBookEntity(
      id: 'preseeded_maulid_barzanji',
      title: 'Maulid Barzanji',
      arabicTitle: 'مولد البرزنجي',
      category: 'maulid',
      assetPath: 'assets/pdfs/maulid_barzanji.pdf',
      description: 'Kitab Maulid Al-Barzanji karangan Syaikh Ja\'far bin Hasan Al-Barzanji.',
      createdAt: DateTime(2025, 1, 1),
    ),
    PdfBookEntity(
      id: 'preseeded_istighosah',
      title: 'Istighosah Akbariyah',
      arabicTitle: 'الاستغاثة',
      category: 'istighosah',
      assetPath: 'assets/pdfs/istighosah.pdf',
      description: 'Bacaan Dzikir dan Doa Istighosah untuk keselamatan dan keberkahan majelis.',
      createdAt: DateTime(2025, 1, 1),
    ),
  ];

  @override
  Future<List<PdfBookEntity>> getBooks({String? category}) async {
    final list = <PdfBookEntity>[..._preseededBooks];

    try {
      final queries = <String>[
        Query.orderDesc('\$createdAt'),
      ];
      if (category != null && category.isNotEmpty && category != 'semua') {
        queries.add(Query.equal('category', category));
      }

      final res = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPerpustakaan,
        queries: queries,
      );

      final remoteBooks = res.rows.map(_fromRow).toList();
      list.addAll(remoteBooks);
    } catch (e) {
      debugPrint('Appwrite colPerpustakaan list error (fallback to preseeded): $e');
    }

    if (category != null && category.isNotEmpty && category != 'semua') {
      return list.where((b) => b.category == category).toList();
    }
    return list;
  }

  @override
  Future<PdfBookEntity> uploadBook({
    required String title,
    required String arabicTitle,
    required String category,
    required String description,
    required String filePath,
    required String createdBy,
  }) async {
    try {
      final file = File(filePath);
      final fileLength = await file.length();
      final fileName = filePath.split('/').last.split('\\').last;

      final storageFile = await _storage.createFile(
        bucketId: AppConfig.bucketPerpustakaan,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: filePath, filename: fileName),
      );

      final downloadUrl =
          '${AppConfig.appwriteEndpoint}/storage/buckets/${AppConfig.bucketPerpustakaan}/files/${storageFile.$id}/view?project=${AppConfig.appwriteProjectId}';

      final nowStr = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPerpustakaan,
        rowId: ID.unique(),
        data: {
          'title': title,
          'arabic_title': arabicTitle,
          'category': category,
          'description': description,
          'file_id': storageFile.$id,
          'file_url': downloadUrl,
          'file_size': fileLength,
          'created_by': createdBy,
          'created_at': nowStr,
          'is_hidden': false,
        },
      );

      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(e.message ?? 'Gagal mengunggah kitab PDF.', code: e.type);
    } catch (e) {
      throw ServerFailure('Gagal mengunggah kitab PDF: $e');
    }
  }

  @override
  Future<void> updateBook({
    required String id,
    required String title,
    required String arabicTitle,
    required String category,
    required String description,
  }) async {
    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPerpustakaan,
        rowId: id,
        data: {
          'title': title,
          'arabic_title': arabicTitle,
          'category': category,
          'description': description,
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(e.message ?? 'Gagal memperbarui info kitab.', code: e.type);
    }
  }

  @override
  Future<void> deleteBook({
    required String id,
    required String fileId,
  }) async {
    try {
      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPerpustakaan,
        rowId: id,
      );

      if (fileId.isNotEmpty) {
        try {
          await _storage.deleteFile(
            bucketId: AppConfig.bucketPerpustakaan,
            fileId: fileId,
          );
        } catch (e) {
          debugPrint('Storage file cleanup warning: $e');
        }
      }
    } on AppwriteException catch (e) {
      throw ServerFailure(e.message ?? 'Gagal menghapus kitab.', code: e.type);
    }
  }

  static PdfBookEntity _fromRow(models.Row row) {
    final d = row.data;
    return PdfBookEntity(
      id: row.$id,
      title: d['title'] as String? ?? '',
      arabicTitle: d['arabic_title'] as String? ?? '',
      category: d['category'] as String? ?? 'lainnya',
      description: d['description'] as String? ?? '',
      fileId: d['file_id'] as String? ?? '',
      fileUrl: d['file_url'] as String? ?? '',
      fileSize: (d['file_size'] as num?)?.toInt() ?? 0,
      createdBy: d['created_by'] as String? ?? '',
      createdAt: DateTime.tryParse(d['created_at'] as String? ?? '') ?? DateTime.now().toUtc(),
      isHidden: (d['is_hidden'] as bool?) ?? false,
    );
  }
}
