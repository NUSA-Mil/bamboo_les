import '../data/seed_data.dart';
import '../models/dish.dart';
import '../models/dish_query.dart';
import '../models/page_result.dart';
import '../models/region.dart';
import 'dish_repository.dart';

class InMemoryDishRepository implements DishRepository {
  final List<Dish> _dishes = [...seedDishes];

  @override
  List<CuisineRegion> getRegions() => List.unmodifiable(seedRegions);

  @override
  CuisineRegion? findRegionById(int id) {
    for (final region in seedRegions) {
      if (region.id == id) return region;
    }
    return null;
  }

  @override
  Future<PageResult<Dish>> find(DishQuery q) async {
    // Имитация сетевой задержки для корректной демонстрации индикатора загрузки
    await Future.delayed(const Duration(milliseconds: 220));

    var rows = _dishes.where((d) => q.includeDeleted || !d.isDeleted).toList();

    // Поиск по названию, оригинальному названию (пиньинь/иероглифы) и артикулу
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

    // Фильтр 1: Регион кухни (включая Харбин / Дунбэй)
    if (q.regionId != null) {
      rows = rows.where((d) => d.regionId == q.regionId).toList();
    }

    // Фильтр 2: Шеф-повар
    if (q.chefId != null) {
      rows = rows.where((d) => d.chefId == q.chefId).toList();
    }

    // Фильтр 3: Категория блюда
    if (q.category != null) {
      rows = rows.where((d) => d.category == q.category).toList();
    }

    // Фильтр 4: Максимальная острота
    if (q.maxSpiciness != null) {
      rows = rows.where((d) => d.spicinessLevel <= q.maxSpiciness!).toList();
    }

    // Фильтр 5: Диапазон цены
    if (q.priceFrom != null) {
      rows = rows.where((d) => d.price >= q.priceFrom!).toList();
    }
    if (q.priceTo != null) {
      rows = rows.where((d) => d.price <= q.priceTo!).toList();
    }

    // Фильтр 6: Только вегетарианские блюда
    if (q.onlyVegetarian) {
      rows = rows.where((d) => d.isVegetarian).toList();
    }

    // Сортировка по 4 полям: title, price, spiciness, weight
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
    return _dishes
        .where((d) => d.chefId == chefId && !d.isDeleted)
        .toList();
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
      // Исправленная версия из ПР2: проверяем сам элемент !d.isDeleted
      final i = _dishes.indexWhere((d) => d.id == id && !d.isDeleted);
      if (i != -1) {
        _dishes[i] = _dishes[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    return count;
  }
}