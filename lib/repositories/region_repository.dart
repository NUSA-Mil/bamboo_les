import '../models/page_result.dart';
import '../models/region.dart';
import '../models/region_query.dart';

abstract interface class RegionRepository {
  List<CuisineRegion> getAllSync({bool includeDeleted = false});
  CuisineRegion? findByIdSync(int id);

  Future<PageResult<CuisineRegion>> find(RegionQuery query);
  Future<CuisineRegion?> findById(int id);
  Future<CuisineRegion> save(CuisineRegion region);

  Future<void> softDelete(int id);
  Future<void> hardDelete(int id);
  Future<void> restore(int id);
  Future<int> deleteMany(List<int> ids);
}