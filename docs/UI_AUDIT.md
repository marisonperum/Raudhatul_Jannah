# Audit Inventaris dan Konsistensi UI

Audit statis berdasarkan source Flutter di `lib/`. Dokumen ini menginventarisasi rute, modul, form, daftar, dan overlay UI serta menandai area yang perlu diseragamkan. Pemeriksaan visual langsung di emulator pada berbagai ukuran layar belum dilakukan.

## Ringkasan

- Sistem tema global di `lib/theme/app_theme.dart` kini menetapkan palet emerald–ivory–emas, tipografi, serta gaya bersama untuk app bar, card, form, dialog, bottom sheet, snackbar, menu, navigasi, tombol, chip, dan pemilih tanggal/waktu dalam mode terang dan gelap.
- Navigasi bawah kini mengikuti tema global untuk warna, label, dan ikon terpilih.
- Implementasi UI tetap tersebar di `lib/screens/`, `lib/screens/dashboard/`, dan `lib/features/*/pages/`; banyak layar mengatur warna, font, radius, dan jarak secara lokal.
- Pola navigasi bercampur antara GoRouter dan `Navigator.push`/`MaterialPageRoute`, termasuk untuk form.
- Fitur Ubah Kata Sandi di Pengaturan saat ini hanya menampilkan snackbar placeholder, belum membuka form.
- Menu Semua Layanan menampilkan beberapa menu ke semua peran, sementara sejumlah rute dibatasi oleh route guard. Perlu menyamakan visibilitas menu dan akses rute.

## Daftar rute aplikasi

Rute didefinisikan di `lib/main.dart`.

| Kelompok | Rute | Tampilan |
|---|---|---|
| Akses awal | `/splash`, `/onboarding` | Splash, onboarding |
| Autentikasi | `/login`, `/register`, `/pending` | Masuk, daftar akun, menunggu persetujuan |
| Beranda dan navigasi | `/dashboard`, `/kegiatan`, `/profil`, `/notifikasi` | Beranda, kegiatan jamaah, profil, inbox notifikasi |
| Komunitas dan konten | `/jamaah`, `/pengurus`, `/ustadz`, `/struktur`, `/galeri`, `/hadits`, `/pengumuman` | Data jamaah, pengurus, asatidzah, struktur organisasi, album foto, pustaka hadits, pengumuman |
| Administrasi | `/ketua`, `/super-admin`, `/manajemen-user`, `/inventaris`, `/agenda`, `/kas-donasi`, `/laporan`, `/pengaturan` | Panel peran, kelola pengguna, aset, agenda, keuangan, laporan, pengaturan |
| Form melalui rute | `/agenda-form`, `/pengumuman-form`, `/hadits-form` | Form agenda, pengumuman, hadits |
| Lainnya | `/polling`, `/debug-notification` | Daftar polling dan alat debug notifikasi |

### Modul dashboard

Dashboard dipecah menjadi widget: header, menu cepat, statistik, agenda terdekat, kajian, polling unggulan, galeri, hadits, kas/donasi, pengumuman, tugas tertunda, dan kartu waktu salat. Sumbernya berada di `lib/screens/dashboard/`.

### Modul fitur dan data

| Modul | Cakupan UI yang teridentifikasi |
|---|---|
| Auth | Masuk, daftar akun, status menunggu, profil sesi |
| Beranda | Sumber konten dan widget dashboard |
| Agenda | Daftar agenda, form agenda, pendaftaran kegiatan |
| Donasi | Form donasi dan form program donasi |
| Galeri | Daftar galeri, form album, unggah foto |
| Hadits | Daftar/pencarian hadits dan form hadits |
| Inventaris | Daftar aset, form tambah/edit dalam dialog |
| Jamaah | Daftar dan pencarian jamaah |
| Kas | Daftar transaksi dan form transaksi |
| Manajemen pengguna | Daftar/pencarian pengguna dan dialog pengelolaan peran/status |
| Notifikasi | Inbox, badge belum dibaca, debug notifikasi |
| Pengumuman | Daftar, form, aksi cetak/unduh |
| Polling | Daftar, detail, pembuatan polling, opsi dan statistik |
| Profil majelis | Form profil majelis |
| Struktur | Struktur organisasi |

Layar tambahan yang tidak berada di folder halaman fitur mencakup login, onboarding, beranda, kegiatan, profil, jamaah, pengurus, asatidzah, struktur, laporan, panel ketua, super admin, pengaturan, dan notifikasi debug di `lib/screens/`.

## Inventaris form

| Form | Implementasi |
|---|---|
| Masuk dan daftar akun | `screens/login_screen.dart`, `screens/register_screen.dart` |
| Agenda | `features/agenda/pages/agenda_form_page.dart` |
| Pengumuman | `features/pengumuman/pages/pengumuman_form_page.dart` |
| Hadits | `features/hadits/pages/hadits_form_page.dart` |
| Transaksi kas | `features/kas/pages/kas_form_page.dart` |
| Donasi dan program donasi | `features/donasi/pages/donation_form_page.dart`, `donation_program_form_page.dart` |
| Album dan unggah foto | `features/galeri/pages/album_form_page.dart`, `gallery_upload_page.dart` |
| Polling | `features/polling/presentation/pages/poll_form_page.dart` |
| Profil majelis | `features/profil_majelis/pages/majelis_profile_form_page.dart` |
| Inventaris | Form tambah/edit berada di dialog `screens/inventaris_screen.dart` |
| Peran/status pengguna | Dialog pengelolaan pada `screens/manajemen_user_screen.dart` dan `screens/super_admin_screen.dart` |

## Inventaris popup, dialog, dan bottom sheet

| Jenis | Lokasi dan fungsi |
|---|---|
| Dialog konfirmasi | Agenda (`agenda_screen.dart`), keluar akun (`pengaturan_screen.dart`), tindakan akun (`dashboard_header.dart`, `ketua_screen.dart`), hapus album/foto dan pratinjau gambar (`galeri_screen.dart`), hapus/kelola aset (`inventaris_screen.dart`), aksi kas/donasi (`kas_donasi_screen.dart`), hapus pengumuman (`pengumuman_screen.dart`), pengelolaan peran/status (`manajemen_user_screen.dart`, `super_admin_screen.dart`), tutup polling (`poll_detail_page_v2.dart`), informasi pembaruan (`services/github_update_service.dart`) |
| Dialog form | Tambah/edit inventaris, pengelolaan pengguna, dan tindakan administrasi |
| Bottom sheet | Semua Layanan (`widgets/semua_layanan_bottom_sheet.dart`), filter jamaah (`jamaah_screen.dart`), detail/aksi kas dan donasi (`kas_donasi_screen.dart`), aksi pengumuman (`pengumuman_screen.dart`), pilihan sumber gambar pada form galeri/kas/donasi, pembaruan aplikasi (`services/github_update_service.dart`) |
| Menu popup | Aksi pada item agenda, kegiatan, galeri, pengumuman, dan kas/donasi |
| Pemilih tanggal/waktu | Form agenda, program donasi, polling, kas, dan inventaris |
| Snackbar | Hasil operasi dan error tersebar di form, layar, dashboard, notifikasi, dan layanan pembaruan |

## Temuan konsistensi dan prioritas

| Prioritas | Temuan | Dampak |
|---|---|---|
| Tinggi | Banyak layar masih memberi warna, font, radius, dan dekorasi secara lokal sehingga mengesampingkan tema global yang baru diseragamkan. Sejumlah widget juga memakai Plus Jakarta Sans sementara tema memakai Inter/Poppins. | Beberapa bagian layar dapat berbeda dari sistem tema, khususnya widget dekoratif dan state yang diberi gaya eksplisit. |
| Tinggi | Menu Semua Layanan memuat item dengan `visible: true` untuk semua peran, sedangkan `main.dart` membatasi beberapa rute administrasi melalui `adminRoutes` (misalnya kas/donasi dan inventaris). | Pengguna dapat melihat menu yang kemudian ditolak oleh route guard; status akses menu dan rute perlu disatukan. |
| Sedang | Navigasi menggunakan GoRouter pada sebagian alur dan `Navigator.push`/`MaterialPageRoute` pada form/fitur lain. | Transisi, perilaku tombol kembali, dan deep link tidak seragam; beberapa halaman tidak tercatat sebagai rute. |
| Sedang | Pola daftar, pencarian, state kosong/loading/error, dialog konfirmasi, dan snackbar dibuat per layar; belum terlihat satu komponen bersama yang dipakai lintas modul. | Jarak, bentuk kartu, aksi, dan pesan status lebih sulit dijaga konsisten. |
| Sedang | Pengaturan > Ubah Kata Sandi hanya menampilkan snackbar bertuliskan “Formulir ubah kata sandi”. | Aksi tampak tersedia tetapi belum menjalankan alur form. |
| Sedang | Penataan UI tersebar di folder layar lama dan folder fitur. | Perubahan desain global perlu menyentuh banyak lokasi dan berisiko menghasilkan tampilan campuran. |

## Rekomendasi penyeragaman

1. Tetapkan token desain tunggal untuk warna, tipografi, jarak, radius, elevasi, dan ukuran kontrol; gunakan token tersebut alih-alih nilai lokal.
2. Lengkapi tema Material untuk app bar, snackbar, menu, navigasi, tombol ikon/FAB, dan komponen daftar.
3. Buat komponen bersama untuk kerangka halaman, header/judul, pencarian dan filter, state daftar (loading/kosong/error), field form, tombol aksi, dialog konfirmasi, serta bottom sheet.
4. Satukan daftar modul dan izin akses: item menu hanya ditampilkan jika role dapat membuka rutenya; gunakan definisi akses yang sama dengan route guard.
5. Pilih satu pola navigasi untuk halaman/form agar transisi dan tombol kembali seragam.
6. Selesaikan atau sembunyikan sementara aksi Ubah Kata Sandi sampai form dan proses penyimpanannya tersedia.
7. Setelah konsolidasi, verifikasi tiap layar pada tema terang/gelap serta ukuran layar kecil dan besar.

## Perubahan visual yang sudah diterapkan

- Tema global dipakai sebagai sumber gaya dasar untuk permukaan halaman, app bar, form, tombol, dialog, bottom sheet, snackbar, navigasi, dan pemilih tanggal/waktu.
- App bar form agenda, album/unggah galeri, donasi, kas, pengumuman, dan profil majelis tidak lagi memaksakan warna emerald dan teks putih lokal; semuanya mengikuti tema aktif.
- Halaman polling (daftar, form, detail, opsi pemilihan, dan hasil) diselaraskan dengan token tema. Detail kini memakai kartu topik yang lebih terstruktur, status tanpa emoji status duplikat, dan hasil/persentase yang mengikuti terang/gelap.
- App bar detail album galeri juga mengikuti tema bersama.

## Pekerjaan yang masih tersisa

- Ini belum merupakan migrasi visual tuntas semua halaman. Layar dashboard, autentikasi, panel peran, keuangan, galeri, laporan, dan pengaturan masih memiliki sejumlah warna, font, gradient, atau dekorasi lokal; perlu dirapikan secara bertahap memakai token bersama.
- Nilai judul/deskripsi seperti satu huruf pada tangkapan layar berasal dari data polling yang disimpan, bukan teks yang dibuat oleh layout. Tampilan kini menempatkannya lebih rapi; isi datanya tetap perlu diperbaiki lewat edit polling.
- Belum dilakukan pemeriksaan seluruh halaman di emulator atau pengujian screenshot untuk berbagai ukuran layar dan mode tema.

Perubahan ini memperbaiki sejumlah permukaan utama dan konsistensi tema form/polling, tetapi belum memenuhi klaim bahwa setiap halaman telah ditata ulang. Penuntasan membutuhkan sweep komponen per modul dan pemeriksaan runtime visual.
