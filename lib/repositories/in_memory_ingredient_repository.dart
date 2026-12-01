import '../core/exceptions.dart';
import '../data/seed_data.dart';
import '../models/dish.dart';
import '../models/ingredient.dart';
import '../models/ingredient_query.dart';
import '../models/page_result.dart';
import 'ingredient_repository.dart';

class InMemoryIngredientRepository implements IngredientRepository {
  final List<Ingredient> _ingredients = [...seedIngredients];
  final List<Dish> Function()? _dishesProvider;

  InMemoryIngredientRepository({
    List<Dish> Function()? dishesProvider,
  }) : _dishesProvider = dishesProvider;

  @override
  List<Ingredient> getAllSync({bool includeDeleted = false}) =>
      List.unmodifiable(
        _ingredients.where((i) => includeDeleted || !i.isDeleted),
      );

  @override
  Ingredient? findByIdSync(int id) {
    for (final item in _ingredients) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<PageResult<Ingredient>> find(IngredientQuery q) async {
    await Future.delayed(const Duration(milliseconds: 140));

    var rows =
        _ingredients.where((i) => q.includeDeleted || !i.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (i) =>
                i.name.toLowerCase().contains(needle) ||
                i.chineseName.toLowerCase().contains(needle) ||
                i.category.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.category != null) {
      rows = rows.where((i) => i.category == q.category).toList();
    }

    if (q.onlyAllergens) {
      rows = rows.where((i) => i.isAllergen).toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'category' =>
          a.category.toLowerCase().compareTo(b.category.toLowerCase()),
        'allergen' => (a.isAllergen ? 1 : 0).compareTo(b.isAllergen ? 1 : 0),
        _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Ingredient>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<Ingredient?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 80));
    return findByIdSync(id);
  }

  @override
  Future<Ingredient> save(Ingredient ingredient) async {
    await Future.delayed(const Duration(milliseconds: 140));

    final normalizedName = ingredient.name.trim().toLowerCase();
    final duplicate = _ingredients.any(
      (i) =>
          i.id != ingredient.id &&
          i.name.trim().toLowerCase() == normalizedName,
    );
    if (duplicate) {
      throw const FieldValidationException({
        'name': 'Ингредиент с таким названием уже есть в справочнике',
      });
    }

    if (ingredient.id == 0) {
      final nextId = _ingredients.isEmpty
          ? 1
          : _ingredients.map((i) => i.id).reduce((a, b) => a > b ? a : b) + 1;
      final created = Ingredient(
        id: nextId,
        name: ingredient.name.trim(),
        chineseName: ingredient.chineseName.trim(),
        category: ingredient.category.trim(),
        isAllergen: ingredient.isAllergen,
      );
      _ingredients.add(created);
      return created;
    }

    final idx = _ingredients.indexWhere((i) => i.id == ingredient.id);
    if (idx == -1) throw StateError('Ингредиент #${ingredient.id} не найден');
    final updated = ingredient.copyWith(
      name: ingredient.name.trim(),
      chineseName: ingredient.chineseName.trim(),
      category: ingredient.category.trim(),
      isAllergen: ingredient.isAllergen,
    );
    _ingredients[idx] = updated;
    return updated;
  }

  void _ensureCanDelete(int ingredientId) {
    final usedInDishes = _dishesProvider
            ?.call()
            .where(
              (d) => d.recipeItems
                  .any((item) => item.ingredientId == ingredientId),
            )
            .length ??
        0;
    if (usedInDishes > 0) {
      throw EntityInUseException(
        'Невозможно удалить ингредиент: он входит в техкарту блюд ($usedInDishes шт.).',
      );
    }
  }

  @override
  Future<void> softDelete(int id) async {
    _ensureCanDelete(id);
    final i = _ingredients.indexWhere((item) => item.id == id);
    if (i == -1) throw StateError('Ингредиент #$id не найден');
    _ingredients[i] = _ingredients[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> hardDelete(int id) async {
    _ensureCanDelete(id);
    _ingredients.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> restore(int id) async {
    final i = _ingredients.indexWhere((item) => item.id == id);
    if (i == -1) throw StateError('Ингредиент #$id не найден');
    _ingredients[i] = _ingredients[i].copyWith(clearDeletedAt: true);
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    for (final id in ids) {
      _ensureCanDelete(id);
    }
    var count = 0;
    for (final id in ids) {
      final i =
          _ingredients.indexWhere((item) => item.id == id && !item.isDeleted);
      if (i != -1) {
        _ingredients[i] = _ingredients[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    return count;
  }
}