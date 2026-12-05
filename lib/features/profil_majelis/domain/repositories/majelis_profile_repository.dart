// ============================================================================
// MAJELIS PROFILE REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/majelis_profile_entity.dart';

abstract class MajelisProfileRepository {
  Future<MajelisProfile?> getProfile();
  Future<void> updateProfile({
    required String id,
    required String title,
    required String description,
    required String address,
    required String phone,
    required String mapLink,
    required String imageUrl,
  });
}
