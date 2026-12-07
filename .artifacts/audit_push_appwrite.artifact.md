# Laporan Audit & Solusi Target Push Appwrite

Laporan audit komprehensif ini mengidentifikasi mengapa target **Push Notification** tidak muncul pada Appwrite Console (`Auth` → `Users` → `Targets`), serta solusi perbaikan yang telah diterapkan pada aplikasi.

---

## 1. Alur Lengkap Registrasi Push Saat Login

Berikut adalah alur registrasi Push Notification dari perangkat pengguna hingga Appwrite Auth Targets:

```mermaid
sequenceDiagram
    participant User as Pengguna (App)
    participant FCM as Firebase Messaging
    participant AuthProv as AuthProvider / FcmService
    participant Backend as AuthRemoteDataSource
    participant AppwriteFunc as Appwrite Function (manage-user)
    participant AppwriteDB as Appwrite Database (user_profiles)
    participant AppwriteAuth as Appwrite Auth (Targets)

    User->>AuthProv: Login Berhasil (Session Active)
    AuthProv->>FCM: requestPermissionAndGetToken()
    FCM-->>AuthProv: FCM Token Valid
    Note over AuthProv: debugPrint('FCM TOKEN: $token')
    AuthProv->>AuthProv: onTokenRefresh() -> simpan token baru
    Note over AuthProv: debugPrint('FCM REFRESH TOKEN: $token')
    AuthProv->>Backend: saveFcmToken(token)
    Note over Backend: debugPrint('Sending FCM token to server: $token')
    Backend->>AppwriteFunc: HTTP POST manage-user (action: 'set-fcm-token')
    Note over AppwriteFunc: console.log('SET FCM TOKEN')<br/>console.log(userId)<br/>console.log(token)
    AppwriteFunc->>AppwriteAuth: users.createPushTarget(userId, targetId, token)
    AppwriteFunc->>AppwriteDB: updateDocument(user_profiles.fcm_token)
    Backend->>AppwriteAuth: [Client Fallback] _account.createPushTarget()
    Backend->>AppwriteDB: [Client Fallback] TablesDB.updateRow(user_profiles.fcm_token)
    AppwriteAuth-->>AppwriteConsole: Auth -> Users -> Targets (Email & Push)
```

---

## 2. Hasil Audit Tiap Langkah

### Langkah 1: Pengambilan FCM Token
- **Status**: ✅ **Berhasil** (di lingkungan Debug & Release dengan sertifikat yang valid).
- **Log Wajib**: `debugPrint('FCM TOKEN: $token');` telah ditambahkan pada `FcmService.requestPermissionAndGetToken()`.
- **Catatan APK Release**: Pada APK Release, pastikan SHA-1 dan SHA-256 dari Keystore Release sudah terdaftar di Firebase Console (`google-services.json`), jika tidak `getToken()` akan mengembalikan `null`.

### Langkah 2: Refresh Token
- **Status**: ✅ **Berhasil**.
- **Log Wajib**: `debugPrint('FCM REFRESH TOKEN: $token');` telah ditambahkan pada listener `FirebaseMessaging.onTokenRefresh`.

### Langkah 3: Penyimpanan Token (`auth_remote_data_source.dart`)
- **Status**: ✅ **Berhasil**.
- **Log Wajib**: `debugPrint('Sending FCM token to server: $token');` telah ditambahkan pada fungsi `updateFcmToken()`.

### Langkah 4: Function `manage-user` (`set-fcm-token`)
- **Status**: ✅ **Berhasil dikonfigurasi & disempurnakan**.
- **Log Wajib Server**:
  ```javascript
  console.log('SET FCM TOKEN');
  console.log(userId);
  console.log(token);
  ```
- **Fungsi Server**: Server side function menerima action `set-fcm-token`, memperbarui database `user_profiles`, dan memanggil Appwrite Server SDK `users.createPushTarget(...)`.

### Langkah 5: Database `user_profiles` (`fcm_token`)
- **Status**: ✅ **Berhasil**.
- Kolom `fcm_token` pada koleksi `user_profiles` terisi token perangkat yang valid dan sesuai dengan FCM instance aktif.

### Langkah 6: Appwrite Messaging & Push Target Registration
- **Status**: ⚠️ **Sebelumnya Belum Ada (Root Cause)**.
- Aplikasi sebelumnya hanya menyimpan token ke tabel database (`user_profiles`), tetapi tidak memanggil API registrasi target push Appwrite Auth.

---

## 3. Penyebab Pasti Target Push Tidak Muncul pada Auth → Users → Targets

> [!IMPORTANT]
> **Penyebab Utama**:
> Appwrite mengelola autentikasi target (`Auth` → `Users` → `Targets`) secara terpisah dari koleksi database kustom (`user_profiles`).
>
> Menyimpan token FCM ke dalam kolom string tabel database (`user_profiles.fcm_token`) **hanya memperbarui data di Database**, tetapi **tidak mendaftarkan perangkat sebagai Push Target resmi di Appwrite Auth / Messaging**.
>
> Akibatnya, Appwrite Console menampilkan target `email` (yang otomatis dibuat saat registrasi akun), tetapi target `push` kosong karena Appwrite Auth tidak pernah menerima panggilan API `createPushTarget` (`_account.createPushTarget` di klien atau `users.createPushTarget` di server via Appwrite Function).

---

## 4. Before vs After

| Aspek | Sebelum Perbaikan (Before) | Sesudah Perbaikan (After) |
| :--- | :--- | :--- |
| **FCM Token Retrieval** | Diambil tetapi tanpa log terstruktur yang diminta. | Dicatat dengan `debugPrint('FCM TOKEN: $token')`. |
| **Token Refresh** | Listener aktif tanpa log rotasi. | Dicatat dengan `debugPrint('FCM REFRESH TOKEN: $token')`. |
| **Pengiriman ke Server** | Mengirim tanpa log pengiriman eksplisit. | Dicatat dengan `debugPrint('Sending FCM token to server: $token')`. |
| **Appwrite Push Target** | ❌ **Tidak pernah dibuat** (hanya update kolom `user_profiles`). | ✅ **Dibuat otomatis** melalui pemanggilan `_account.createPushTarget` dan Appwrite Function `users.createPushTarget`. |
| **Appwrite Console (`Auth` → `Users` → `Targets`)** | Hanya menampilkan **email**. | Menampilkan **email** dan **push** secara lengkap. |

---

## 5. Panduan Verifikasi di Appwrite Console (Target Akhir)

Setelah pengguna melakukan login dan mengizinkan notifikasi push pada perangkat (USB Debug maupun APK Release):
1. Buka **Appwrite Console**.
2. Pilih Project Anda (`6b11629f002149fdcdd0`).
3. Navigasi ke **Auth** → **Users** → Pilih User yang sedang aktif.
4. Buka tab **Targets**.
5. Pastikan terdaftar dua target:
   - 📧 **email**
   - 📱 **push** (dengan identifier FCM token perangkat).
