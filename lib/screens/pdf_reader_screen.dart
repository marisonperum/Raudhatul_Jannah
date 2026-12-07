// ============================================================================
// PDF READER SCREEN — Pemutar Kitab PDF Interaktif (Nuansa Premium Islami)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';

import '../features/perpustakaan/domain/entities/perpustakaan_entity.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';

class PdfReaderScreen extends StatefulWidget {
  final PdfBookEntity book;

  const PdfReaderScreen({super.key, required this.book});

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  late PdfControllerPinch _pdfController;
  bool _isDarkMode = false;
  bool _showToolbars = true;
  bool _isBookmarked = false;
  int _actualPageNumber = 1;
  int _allPagesCount = 0;
  int _savedLastPage = 1;
  bool _showResumeBanner = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _savedLastPage = LocalStorageService.getPdfLastPage(widget.book.id);
    _initPdfController();
  }

  Future<void> _initPdfController() async {
    try {
      if (widget.book.assetPath.isNotEmpty) {
        _pdfController = PdfControllerPinch(
          document: PdfDocument.openAsset(widget.book.assetPath),
        );
      } else if (widget.book.fileUrl.isNotEmpty) {
        final bytes = await http.readBytes(Uri.parse(widget.book.fileUrl));
        _pdfController = PdfControllerPinch(
          document: PdfDocument.openData(bytes),
        );
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Lokasi berkas PDF tidak ditemukan.';
        });
        return;
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (_savedLastPage > 1) {
            _showResumeBanner = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat berkas PDF: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _actualPageNumber = page;
    });
    LocalStorageService.setPdfLastPage(widget.book.id, page);
  }

  void _showJumpToPageDialog() {
    final controller = TextEditingController(text: '$_actualPageNumber');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Lompat ke Halaman', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Masukkan nomor halaman (1 - $_allPagesCount):',
              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.emeraldPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final page = int.tryParse(controller.text.trim());
              if (page != null && page >= 1 && page <= _allPagesCount) {
                _pdfController.animateToPage(pageNumber: page);
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Nomor halaman harus antara 1 dan $_allPagesCount')),
                );
              }
            },
            child: const Text('Buka Halaman'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F5EE);

    return Scaffold(
      backgroundColor: bgColor,
      body: _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(color: Colors.red.shade700),
                    ),
                  ],
                ),
              ),
            )
          : _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldPrimary))
              : Stack(
                  children: [
                    // ========================================================
                    // AREA UTAMA PDF (Didesain seperti Lembaran Kitab Fisik)
                    // ========================================================
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _showToolbars = !_showToolbars);
                        },
                        child: Container(
                          color: bgColor,
                          padding: const EdgeInsets.fromLTRB(8, 80, 8, 76),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.goldLuxury.withValues(alpha: 0.35),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: _isDarkMode ? 0.4 : 0.08),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: PdfViewPinch(
                                controller: _pdfController,
                                onDocumentLoaded: (document) {
                                  setState(() {
                                    _allPagesCount = document.pagesCount;
                                  });
                                },
                                onPageChanged: _onPageChanged,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ========================================================
                    // HEADER PREMIUM ISLAMI (Animated Show/Hide)
                    // ========================================================
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      top: _showToolbars ? 0 : -110,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.fromLTRB(12, MediaQuery.of(context).padding.top + 4, 12, 12),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF021B18),
                              Color(0xFF04302A),
                              Color(0xFF08483E),
                            ],
                          ),
                          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                              onPressed: () => Navigator.pop(context),
                              tooltip: 'Kembali',
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.book.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (widget.book.arabicTitle.isNotEmpty)
                                    Text(
                                      widget.book.arabicTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.amiri(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.goldSoft,
                                        height: 1.2,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            // Quick Header Action Icons
                            IconButton(
                              tooltip: _isBookmarked ? 'Tersimpan' : 'Simpan Halaman',
                              icon: Icon(
                                _isBookmarked ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: _isBookmarked ? AppColors.goldSoft : Colors.white70,
                                size: 22,
                              ),
                              onPressed: () {
                                setState(() => _isBookmarked = !_isBookmarked);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      _isBookmarked
                                          ? 'Halaman $_actualPageNumber ditandai sebagai favorit.'
                                          : 'Tanda favorit dihapus.',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'Lompat Halaman',
                              icon: const Icon(Icons.pin_end_rounded, color: AppColors.goldSoft, size: 22),
                              onPressed: _showJumpToPageDialog,
                            ),
                            IconButton(
                              tooltip: _isDarkMode ? 'Mode Terang (#F8F5EE)' : 'Mode Malam (#121212)',
                              icon: Icon(
                                _isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                                color: Colors.white,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ========================================================
                    // PROMPT RESUME POSISI TERAKHIR (Floating Banner)
                    // ========================================================
                    if (_showResumeBanner && _savedLastPage > 1)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        top: _showToolbars ? 105 : 20,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.goldLuxury, width: 1.2),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bookmark_added_rounded, color: AppColors.goldSoft, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Terakhir membaca Halaman $_savedLastPage',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _pdfController.animateToPage(pageNumber: _savedLastPage);
                                  setState(() => _showResumeBanner = false);
                                },
                                child: Text(
                                  'Lanjutkan',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.goldSoft,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 18),
                                onPressed: () => setState(() => _showResumeBanner = false),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // ========================================================
                    // BOTTOM FLOATING NAVBAR (Pill Toolbar Glassmorphism)
                    // ========================================================
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      bottom: _showToolbars ? 20 : -90,
                      left: 24,
                      right: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF063D36).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: AppColors.goldLuxury.withValues(alpha: 0.4),
                            width: 1.2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 14,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Previous Page Button
                            IconButton(
                              icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26),
                              tooltip: 'Halaman Sebelumnya',
                              onPressed: _actualPageNumber > 1
                                  ? () => _pdfController.animateToPage(
                                        pageNumber: _actualPageNumber - 1,
                                      )
                                  : null,
                            ),

                            // Page Counter (Tap to Jump)
                            GestureDetector(
                              onTap: _showJumpToPageDialog,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.goldLuxury.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  '$_actualPageNumber / $_allPagesCount',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.goldSoft,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),

                            // Next Page Button
                            IconButton(
                              icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 26),
                              tooltip: 'Halaman Berikutnya',
                              onPressed: _actualPageNumber < _allPagesCount
                                  ? () => _pdfController.animateToPage(
                                        pageNumber: _actualPageNumber + 1,
                                      )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
