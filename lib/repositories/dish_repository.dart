import '../models/dish.dart';
import '../models/dish_query.dart';
import '../models/page_result.dart';
import '../models/region.dart';

abstract interface class DishRepository {
  List<CuisineRegion> getRegions();
  CuisineRegion? findRegionById(int id);
  List<Dish> getAllSync({bool includeDeleted = false});

  Future<PageResult<Dish>> find(DishQuery query);
  Future<Dish?> findById(int id);
  Future<List<Dish>> findByChefId(int chefId);
  Future<List<Dish>> findByIngredientId(int ingredientId);
  Future<Dish> save(Dish dish);

  Future<void> softDelete(int id);
  Future<void> hardDelete(int id);
  Future<void> restore(int id);
  Future<int> deleteMany(List<int> ids);
}