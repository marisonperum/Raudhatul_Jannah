// ============================================================================
// DEPENDENCY TYPE — Type-safe Enum for Parent Entity & Child Dependencies
// ============================================================================
enum DependencyType {
  donationProgram('donation_programs', 'Program Donasi'),
  event('events', 'Agenda / Kegiatan'),
  poll('polls', 'Musyawarah / Polling'),
  album('albums', 'Album Galeri'),
  announcement('announcements', 'Pengumuman'),
  organizationMember('organization_structure', 'Anggota Struktur'),
  inventory('inventaris', 'Inventaris'),
  hadits('hadiths', 'Pustaka Hadits');

  final String collectionId;
  final String displayName;

  const DependencyType(this.collectionId, this.displayName);
}
