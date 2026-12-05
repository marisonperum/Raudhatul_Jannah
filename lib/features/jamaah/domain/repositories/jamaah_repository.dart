// ============================================================================
// JAMAAH REPOSITORY — kontrak domain layer (read-only)
// ============================================================================
import '../entities/jamaah_member_entity.dart';

abstract class JamaahRepository {
  /// Daftar anggota jamaah dari tabel user_profiles (read-only).
  Future<List<JamaahMember>> listJamaah();
}
