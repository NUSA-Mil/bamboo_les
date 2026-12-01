import '../core/exceptions.dart';
import '../data/seed_data.dart';
import '../models/dish.dart';
import '../models/dish_query.dart';
import '../models/page_result.dart';
import '../models/region.dart';
import 'dish_repository.dart';
import 'region_repository.dart';

class InMemoryDishRepository implements DishRepository {
  final List<Dish> _dishes = [...seedDishes];
  final RegionRepository? _regionRepo;

  InMemoryDishRepository([this._regionRepo]);

  @override
  List<CuisineRegion> getRegions() =>
      _regionRepo?.getAllSync() ?? List.unmodifiable(seedRegions);

  @override
  CuisineRegion? findRegionById(int id) {
    if (_regionRepo != null) return _regionRepo.findByIdSync(id);
    for (final region in seedRegions) {
      if (region.id == id) return region;
    }
    return null;
  }

  @override
  List<Dish> getAllSync({bool includeDeleted = false}) =>
      List.unmodifiable(_dishes.where((d) => includeDeleted || !d.isDeleted));

  @override
  Future<PageResult<Dish>> find(DishQuery q) async {
    await Future.delayed(const Duration(milliseconds: 220));

    var rows = _dishes.where((d) => q.includeDeleted || !d.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (d) =>
                d.title.toLowerCase().contains(needle) ||
                d.originalTitle.toLowerCase().contains(needle) ||
                d.articleCode.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.regionId != null) {
      rows = rows.where((d) => d.regionId == q.regionId).toList();
    }
    if (q.chefId != null) {
      rows = rows.where((d) => d.chefId == q.chefId).toList();
    }
    if (q.category != null) {
      rows = rows.where((d) => d.category == q.category).toList();
    }
    if (q.maxSpiciness != null) {
      rows = rows.where((d) => d.spicinessLevel <= q.maxSpiciness!).toList();
    }
    if (q.priceFrom != null) {
      rows = rows.where((d) => d.price >= q.priceFrom!).toList();
    }
    if (q.priceTo != null) {
      rows = rows.where((d) => d.price <= q.priceTo!).toList();
    }
    if (q.onlyVegetarian) {
      rows = rows.where((d) => d.isVegetarian).toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'price' => a.price.compareTo(b.price),
        'spiciness' => a.spicinessLevel.compareTo(b.spicinessLevel),
        'weight' => a.weightGrams.compareTo(b.weightGrams),
        'articleCode' =>
          a.articleCode.toLowerCase().compareTo(b.articleCode.toLowerCase()),
        _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Dish>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<Dish?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    for (final dish in _dishes) {
      if (dish.id == id) return dish;
    }
    return null;
  }

  @override
  Future<List<Dish>> findByChefId(int chefId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _dishes.where((d) => d.chefId == chefId && !d.isDeleted).toList();
  }

  @override
  Future<List<Dish>> findByIngredientId(int ingredientId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _dishes
        .where(
          (d) =>
              !d.isDeleted &&
              d.recipeItems.any((item) => item.ingredientId == ingredientId),
        )
        .toList();
  }

  @override
  Future<Dish> save(Dish dish) async {
    await Future.delayed(const Duration(milliseconds: 140));

    final normalizedCode = dish.articleCode.trim().toUpperCase();
    final duplicateCode = _dishes.any(
      (d) =>
          d.id != dish.id &&
          d.articleCode.trim().toUpperCase() == normalizedCode,
    );
    if (duplicateCode) {
      throw const FieldValidationException({
        'articleCode': 'Блюдо с таким артикулом уже зарегистрировано в меню',
      });
    }

    if (dish.id == 0) {
      final nextId = _dishes.isEmpty
          ? 1
          : _dishes.map((d) => d.id).reduce((a, b) => a > b ? a : b) + 1;
      final created = Dish(
        id: nextId,
        articleCode: normalizedCode,
        title: dish.title.trim(),
        originalTitle: dish.originalTitle.trim(),
        regionId: dish.regionId,
        chefId: dish.chefId,
        category: dish.category,
        spicinessLevel: dish.spicinessLevel,
        price: dish.price,
        weightGrams: dish.weightGrams,
        isVegetarian: dish.isVegetarian,
        description: dish.description.trim(),
        recipeItems: List.unmodifiable(dish.recipeItems),
      );
      _dishes.add(created);
      return created;
    }

    final idx = _dishes.indexWhere((d) => d.id == dish.id);
    if (idx == -1) throw StateError('Блюдо #${dish.id} не найдено');
    final updated = dish.copyWith(
      articleCode: normalizedCode,
      title: dish.title.trim(),
      originalTitle: dish.originalTitle.trim(),
      regionId: dish.regionId,
      chefId: dish.chefId,
      category: dish.category,
      spicinessLevel: dish.spicinessLevel,
      price: dish.price,
      weightGrams: dish.weightGrams,
      isVegetarian: dish.isVegetarian,
      description: dish.description.trim(),
      recipeItems: List.unmodifiable(dish.recipeItems),
    );
    _dishes[idx] = updated;
    return updated;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _dishes.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Блюдо #$id не найдено');
    _dishes[i] = _dishes[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> hardDelete(int id) async {
    _dishes.removeWhere((d) => d.id == id);
  }

  @override
  Future<void> restore(int id) async {
    final i = _dishes.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Блюдо #$id не найдено');
    _dishes[i] = _dishes[i].copyWith(clearDeletedAt: true);
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _dishes.indexWhere((d) => d.id == id && !d.isDeleted);
      if (i != -1) {
        _dishes[i] = _dishes[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    return count;
  }
}