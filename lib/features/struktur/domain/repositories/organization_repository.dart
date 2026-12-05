// ============================================================================
// ORGANIZATION REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/organization_member_entity.dart';

abstract class OrganizationRepository {
  Future<List<OrganizationMember>> getMembers();
}
