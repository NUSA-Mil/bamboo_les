import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/page_result.dart';

abstract interface class ClubMemberRepository {
  List<ClubMember> getAllSync({bool includeDeleted = false});

  Future<PageResult<ClubMember>> find(ClubMemberQuery query);
  Future<ClubMember?> findById(int id);
  Future<ClubMember> save(ClubMember member);

  Future<void> softDelete(int id);
  Future<void> hardDelete(int id);
  Future<void> restore(int id);
  Future<int> deleteMany(List<int> ids);
}