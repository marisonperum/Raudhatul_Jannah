// ============================================================================
// ORGANIZATION REPOSITORY — kontrak domain layer (CRUD via Appwrite)
// ============================================================================
import '../entities/organization_member_entity.dart';

abstract class OrganizationRepository {
  Future<List<OrganizationMember>> getMembers();

  Future<OrganizationMember> createMember({
    required String name,
    required String position,
    required String category,
    String photoUrl,
    String period,
    int sortingOrder,
  });

  Future<OrganizationMember> updateMember(
    String id, {
    required String name,
    required String position,
    required String category,
    String photoUrl,
    String period,
    int sortingOrder,
  });

  Future<void> deleteMember(String id);
}
