# Rencana Implementasi: Penyempurnaan Final UI Al-Qur'an Digital

Penyempurnaan 10 poin utama untuk menghadirkan pengalaman Al-Qur'an Digital kelas dunia yang sangat nyaman, ramah lansia, informatif, dan memiliki Mode Sepia serta Quick Jump Chips.

## User Review Required

- **Hero Header yang Proporsional**: Tinggi hero header dikurangi (`~220px`) agar kartu "Lanjutkan Membaca" langsung terlihat utuh tanpa perlu scroll.
- **Nama Arab Menonjol & Card Compact**: Ukuran font nama Arab surah diperbesar 15-20% (`Amiri`), tinggi card surah dibuat lebih ringkas agar muat lebih banyak dalam satu layar.
- **Informasi Juz Awal**: Subtitle surah mencakup informasi Juz awal (`Pembukaan • 7 Ayat • Makkiyah • Juz 1`).
- **Quick Jump Chips**: Chip cepat (`2:255`, `2:30-100`, `18:1-10`) yang otomatis mengisi kolom lompat cepat saat ditekan.
- **Mode Sepia**: Penambahan opsi tema baca Sepia (krem lembut) di samping mode Terang dan Gelap.
- **Empty States Kaya Visual**: Tampilan kosong yang estetis untuk Bookmark dan Favorit.

## Proposed Changes

### [Quran UI Final Polish Package] (`lib/features/quran/pages/`, `lib/features/quran/providers/`)

#### [MODIFY] [quran_providers.dart](file:///G:/Android%20Files/majelis_taklim_raudhatul_jannah/lib/features/quran/providers/quran_providers.dart)
- Menambahkan `quranThemeModeProvider` (light, dark, sepia) untuk mendukung Mode Sepia.

#### [MODIFY] [quran_home_page.dart](file:///G:/Android%20Files/majelis_taklim_raudhatul_jannah/lib/features/quran/pages/quran_home_page.dart)
- Menyesuaikan `expandedHeight` SliverAppBar ke `220.0` agar card "Lanjutkan Membaca" tampil penuh.
- Memperbesar font nama Arab surah (`Amiri`, `24px`).
- Memperringkas tinggi card surah dengan informasi lengkap termasuk Juz awal.
- Menambahkan Quick Jump Chips (`2:255`, `2:30-100`, `18:1-10`).
- Menambahkan indikator Last Read langsung pada card surah jika surah tersebut pernah dibaca.
- Menambahkan Empty States informatif untuk Bookmark dan Favorit.

#### [MODIFY] [surah_detail_page.dart](file:///G:/Android%20Files/majelis_taklim_raudhatul_jannah/lib/features/quran/pages/surah_detail_page.dart)
- Mendukung Mode Sepia pada halaman baca Al-Qur'an (background krem lembut `#FBF8F1`, teks cokelat tua `#3E2723`).

## Verification Plan

### Automated Tests
- `flutter analyze` untuk memastikan tidak ada error kompilasi.

### Manual Verification
- Uji tampilan awal (Hero Header & Card Lanjutkan Membaca terlihat utuh tanpa scroll).
- Uji Quick Jump Chips (`2:255`, dll.).
- Uji card surah (Nama Arab besar, info Juz awal, penanda last read).
- Uji Mode Sepia pada halaman pembacaan.
- Uji Empty State saat bookmark atau favorit kosong.
