// ============================================================================
// GITHUB UPDATE SERVICE — In-App Download & Install dari GitHub Releases
// ============================================================================
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

class GithubUpdateService {
  GithubUpdateService._();

  static const String githubOwner = 'marisonperum';
  static const String githubRepo = 'Raudhatul_Jannah';

  /// Ambil info versi terpasang dan versi rilis terbaru dari GitHub secara dinamis.
  static Future<Map<String, String>> fetchVersionInfo() async {
    String currentVersion = '1.0.6';
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (packageInfo.version.isNotEmpty) {
        currentVersion = packageInfo.version;
      }
    } catch (_) {}

    String remoteVersion = currentVersion;
    try {
      final rawUrl = Uri.parse(
        'https://raw.githubusercontent.com/$githubOwner/$githubRepo/main/version.json',
      );
      final rawResponse = await http.get(rawUrl).timeout(const Duration(seconds: 4));
      if (rawResponse.statusCode == 200) {
        final data = jsonDecode(rawResponse.body);
        final tag = (data['version'] ?? '').toString().replaceAll('v', '').trim();
        if (tag.isNotEmpty) {
          remoteVersion = tag;
        }
      }
    } catch (_) {}

    return {
      'current': currentVersion,
      'latest': remoteVersion,
    };
  }

  /// Cek pembaruan dari GitHub Raw version.json (Utama) & REST API (Fallback).
  static Future<void> checkForUpdates(
    BuildContext context, {
    bool manualCheck = false,
  }) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      String remoteTagName = '';
      String releaseNotes = '';
      String htmlUrl = 'https://github.com/$githubOwner/$githubRepo/releases';
      String apkDownloadUrl = '';

      // 1. Coba baca dari GitHub Raw CDN version.json (Tanpa Rate Limit API)
      final rawUrl = Uri.parse(
        'https://raw.githubusercontent.com/$githubOwner/$githubRepo/main/version.json',
      );

      bool loadedFromRaw = false;
      try {
        final rawResponse = await http.get(rawUrl);
        if (rawResponse.statusCode == 200) {
          final data = jsonDecode(rawResponse.body);
          remoteTagName = (data['version'] ?? '').toString();
          apkDownloadUrl = (data['apk_url'] ?? '').toString();
          releaseNotes = (data['release_notes'] ?? 'Pembaruan versi terbaru aplikasi.').toString();
          if (remoteTagName.isNotEmpty && apkDownloadUrl.isNotEmpty) {
            loadedFromRaw = true;
          }
        }
      } catch (_) {}

      // 2. Jika Raw CDN gagal, fallback ke GitHub REST API Releases
      if (!loadedFromRaw) {
        final apiUrl = Uri.parse(
          'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest',
        );
        final apiResponse = await http.get(apiUrl, headers: {
          'Accept': 'application/vnd.github.v3+json',
          'User-Agent': 'RaudhatulJannahApp/1.0',
        });

        if (apiResponse.statusCode == 200) {
          final data = jsonDecode(apiResponse.body);
          remoteTagName = data['tag_name'] ?? data['tagName'] ?? '1.0.0';
          releaseNotes = data['body'] ?? 'Pemeriksaan pembaruan aplikasi.';
          htmlUrl = data['html_url'] as String? ?? htmlUrl;

          final assets = data['assets'] as List<dynamic>?;
          if (assets != null) {
            for (final asset in assets) {
              final name = (asset['name'] as String? ?? '').toLowerCase();
              if (name.endsWith('.apk')) {
                apkDownloadUrl = (asset['browser_download_url'] as String?) ?? '';
                break;
              }
            }
          }
        } else if (manualCheck && context.mounted) {
          if (apiResponse.statusCode == 403) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Batas kuota API tercapai. Buka halaman rilis di browser?'),
                backgroundColor: AppColors.emeraldDark,
                behavior: SnackBarBehavior.floating,
                action: SnackBarAction(
                  label: 'Buka Web',
                  textColor: AppColors.goldLuxury,
                  onPressed: () async {
                    final uri = Uri.parse(htmlUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ),
            );
            return;
          } else if (apiResponse.statusCode == 404) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Aplikasi Anda sudah menggunakan versi terbaru (v$currentVersion).'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
            return;
          }
        }
      }

      final remoteVersion = remoteTagName.replaceAll(RegExp(r'[^0-9.]'), '');
      final localVersion = currentVersion.replaceAll(RegExp(r'[^0-9.]'), '');

      if (_isNewerVersion(localVersion, remoteVersion)) {
        if (context.mounted) {
          _showUpdateDialog(
            context,
            version: remoteTagName.startsWith('v') ? remoteTagName : 'v$remoteTagName',
            releaseNotes: releaseNotes,
            htmlUrl: htmlUrl,
            apkUrl: apkDownloadUrl.isNotEmpty ? apkDownloadUrl : htmlUrl,
          );
        }
      } else if (manualCheck && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Aplikasi Anda sudah menggunakan versi terbaru (v$currentVersion).'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on SocketException catch (_) {
      if (manualCheck && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat terhubung ke internet. Silakan periksa jaringan Anda.'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (manualCheck && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memeriksa pembaruan: $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static bool _isNewerVersion(String local, String remote) {
    try {
      final localParts = local.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final remoteParts = remote.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      for (var i = 0; i < remoteParts.length; i++) {
        final l = i < localParts.length ? localParts[i] : 0;
        final r = remoteParts[i];
        if (r > l) return true;
        if (r < l) return false;
      }
    } catch (_) {}
    return false;
  }

  static void _showUpdateDialog(
    BuildContext context, {
    required String version,
    required String releaseNotes,
    required String htmlUrl,
    required String apkUrl,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkCard
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.system_update_rounded,
                      color: AppColors.emeraldPrimary, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pembaruan Tersedia!',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Versi baru ($version) siap diunduh.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.goldLuxury,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Catatan Rilis:',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
                ),
              ),
              child: Text(
                releaseNotes,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                Navigator.pop(sheetContext);
                _downloadAndInstallApk(context, apkUrl, htmlUrl);
              },
              icon: const Icon(Icons.download_rounded),
              label: Text(
                'Unduh & Pasang Langsung',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: Text(
                'Nanti Saja',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Download APK langsung di dalam aplikasi dan buka untuk instalasi.
  static Future<void> _downloadAndInstallApk(
    BuildContext context,
    String apkUrl,
    String fallbackHtmlUrl,
  ) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // Jika bukan link file .apk langsung, fallback ke browser
    if (!apkUrl.toLowerCase().endsWith('.apk')) {
      final uri = Uri.parse(fallbackHtmlUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }

    // Tampilkan dialog progress download
    late StateSetter dialogState;
    double progress = 0.0;
    String statusText = 'Memulai mengunduh pembaruan...';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: StatefulBuilder(
            builder: (context, setState) {
              dialogState = setState;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: AppColors.emeraldPrimary),
                  const SizedBox(height: 20),
                  Text(
                    statusText,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: progress > 0 ? progress : null,
                    backgroundColor: Colors.grey.shade200,
                    color: AppColors.emeraldPrimary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    try {
      final client = http.Client();
      final request = http.Request('GET', Uri.parse(apkUrl));
      final response = await client.send(request);

      if (response.statusCode != 200) {
        throw Exception('Gagal mengunduh file (HTTP ${response.statusCode})');
      }

      final contentLength = response.contentLength ?? 0;
      int receivedBytes = 0;

      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/update.apk';
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      final sink = file.openWrite();
      await response.stream.forEach((chunk) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (contentLength > 0) {
          dialogState(() {
            progress = (receivedBytes / contentLength).clamp(0.0, 1.0);
            statusText = 'Mengunduh APK... (${(receivedBytes / 1024 / 1024).toStringAsFixed(1)} MB)';
          });
        }
      });

      await sink.flush();
      await sink.close();
      client.close();

      // Tutup dialog progress setelah file APK selesai diunduh & ditutup
      nav.pop();

      // Buka file APK untuk diinstal oleh sistem Android
      final result = await OpenFilex.open(filePath);
      if (result.type != ResultType.done) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Gagal memasang APK: ${result.message}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunduh pembaruan: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
