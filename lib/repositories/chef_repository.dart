import '../models/chef.dart';
import '../models/chef_query.dart';
import '../models/page_result.dart';

abstract interface class ChefRepository {
  List<Chef> getAllSync({bool includeDeleted = false});
  Chef? findByIdSync(int id);

  Future<PageResult<Chef>> find(ChefQuery query);
  Future<Chef?> findById(int id);
  Future<Chef> save(Chef chef);

  Future<void> softDelete(int id);
  Future<void> hardDelete(int id);
  Future<void> restore(int id);
  Future<int> deleteMany(List<int> ids);
}