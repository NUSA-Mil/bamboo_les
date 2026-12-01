import '../models/ingredient.dart';
import '../models/ingredient_query.dart';
import '../models/page_result.dart';

abstract interface class IngredientRepository {
  List<Ingredient> getAllSync({bool includeDeleted = false});
  Ingredient? findByIdSync(int id);

  Future<PageResult<Ingredient>> find(IngredientQuery query);
  Future<Ingredient?> findById(int id);
  Future<Ingredient> save(Ingredient ingredient);

  Future<void> softDelete(int id);
  Future<void> hardDelete(int id);
  Future<void> restore(int id);
  Future<int> deleteMany(List<int> ids);
}