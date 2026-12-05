// ============================================================================
// CLOUDINARY SERVICE — upload gambar (unsigned preset) + URL optimasi
// ============================================================================
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/app_config.dart';
import '../core/error/failure.dart';

class CloudinaryService {
  CloudinaryService._();

  static const String _baseUrl =
      'https://api.cloudinary.com/v1_1';

  /// Mengunggah [file] ke folder [folder] (mis. 'majelis/galeri').
  /// Mengembalikan [publicId] dari Cloudinary.
  static Future<String> uploadImage(
    File file, {
    required String folder,
  }) async {
    if (AppConfig.cloudinaryCloudName.startsWith('GANTI_')) {
      throw const UploadFailure('Cloudinary belum dikonfigurasi.');
    }

    final ext = file.path.split('.').last.toLowerCase();
    if (!AppConfig.allowedImageExtensions.contains(ext)) {
      throw const ValidationFailure(
        'Format berkas tidak didukung (gunakan JPG, PNG, atau WebP).',
      );
    }
    if (file.lengthSync() > AppConfig.maxImageSizeBytes) {
      throw const ValidationFailure('Ukuran gambar melebihi 5 MB.');
    }

    final uri = Uri.parse('$_baseUrl/${AppConfig.cloudinaryCloudName}/image/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = folder
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    try {
      final response = await request.send().timeout(const Duration(seconds: 60));
      final body = jsonDecode(await response.stream.bytesToString())
          as Map<String, dynamic>;

      if (response.statusCode != 200) {
        throw ServerFailure(
          body['error']?['message'] as String? ?? 'Gagal mengunggah gambar.',
        );
      }
      return body['public_id'] as String;
    } on SocketException {
      throw const NetworkFailure();
    }
  }

  /// URL optimasi untuk ditampilkan di aplikasi (auto format + kualitas).
  static String optimizedUrl(String publicId, {int? width}) {
    final transformation = width != null ? 'w_$width,' : '';
    return 'https://res.cloudinary.com/${AppConfig.cloudinaryCloudName}'
        '/image/upload/${transformation}f_auto,q_auto/$publicId';
  }
}
