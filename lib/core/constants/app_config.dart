// ============================================================================
// KONFIGURASI APLIKASI — MAJELIS TA'LIM RAUDHATUL JANNAH
// ============================================================================
// Nilai di bawah adalah PLACEHOLDER. Ganti dengan kredensial asli.
// Kredensial client-side (endpoint + project ID + upload preset unsigned)
// memang bersifat publik by design, tetapi jangan pernah menaruh API key
// server (Appwrite API key, service account Firebase, Cloudinary API secret)
// di file ini — semuanya harus hidup di sisi server (Appwrite Function).
// ============================================================================

class AppConfig {
  // --- Appwrite -------------------------------------------------------------
  static const String appwriteEndpoint = 'https://sgp.cloud.appwrite.io/v1';
  static const String appwriteProjectId = '6b11629f002149fdcdd0';
  static const String appwriteDatabaseId = '6b116764002795222b5a';

  // ID koleksi (harus sama dengan yang dibuat di Appwrite Console)
  static const String colMajelisProfile = 'majelis_profile';
  static const String colOrganizationStructure = 'organization_structure';
  static const String colEvents = 'events';
  static const String colAnnouncements = 'announcements';
  static const String colCashTransactions = 'cash_transactions';
  static const String colDonationPrograms = 'donation_programs';
  static const String colDonations = 'donations';
  static const String colGalleries = 'galleries';
  static const String colAlbums = 'albums';
  static const String colNotifications = 'notifications';
  static const String colUserProfiles = 'user_profiles';
  static const String colInventaris = 'inventaris';
  static const String colEventRegistrations = 'event_registrations';
  static const String colHadits = 'hadiths';
  static const String colPolls = 'polls';
  static const String colPollOptions = 'poll_options';
  static const String colPollVotes = 'poll_votes';
  static const String colPerpustakaan = 'perpustakaan_digital';
  static const String bucketPerpustakaan = 'bucket_perpustakaan';

  // --- Cloudinary -----------------------------------------------------------
  static const String cloudinaryCloudName = 'sthjgs5o';
  static const String cloudinaryUploadPreset = 'ml_default';

  /// Base folder semua media aplikasi di Cloudinary.
  static const String cloudinaryBaseFolder = 'majelis';

  // --- Batas Upload ----------------------------------------------------------
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  // --- Lain-lain ---------------------------------------------------------------
  static const String fcmTopicAll = 'all';
  static const String fcmTopicPengurus = 'role_pengurus';
  static const String fcmTopicKetua = 'role_ketua';
}
