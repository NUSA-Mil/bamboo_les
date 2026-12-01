import 'package:flutter/foundation.dart';

import '../models/chef.dart';
import '../models/dish.dart';
import '../models/dish_query.dart';
import '../models/page_result.dart';
import '../models/region.dart';
import '../repositories/chef_repository.dart';
import '../repositories/dish_repository.dart';
import 'load_status.dart';

class DishListNotifier extends ChangeNotifier {
  final DishRepository _dishRepository;
  final ChefRepository _chefRepository;

  DishListNotifier(this._dishRepository, this._chefRepository);

  DishQuery _query = const DishQuery();
  PageResult<Dish> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};
  bool _disposed = false;

  DishQuery get query => _query;
  PageResult<Dish> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

  List<CuisineRegion> get regions => _dishRepository.getRegions();
  List<Chef> get chefs => _chefRepository.getAllSync();

  CuisineRegion? regionById(int id) => _dishRepository.findRegionById(id);

  Chef? chefById(int id) {
    for (final c in chefs) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    _safeNotify();

    try {
      _result = await _dishRepository.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = 'Не удалось загрузить меню: $e';
      _status = LoadStatus.error;
    }
    _safeNotify();
  }

  Future<void> applyQuery(DishQuery next) async {
    _query = next;
    _selected.clear(); // Сбрасываем выделение при смене фильтров/страницы
    await load();
  }

  /// Синхронизация состояния с параметрами URL при переходе или кнопке «Назад» в браузере
  Future<void> syncWithQuery(DishQuery urlQuery) async {
    if (_query == urlQuery && _status != LoadStatus.idle) return;
    await applyQuery(urlQuery);
  }

  void toggleSelection(int id) {
    if (_selected.contains(id)) {
      _selected.remove(id);
    } else {
      _selected.add(id);
    }
    _safeNotify();
  }

  void toggleSelectAllOnPage() {
    final pageIds =
        _result.items.where((d) => !d.isDeleted).map((d) => d.id).toSet();
    if (pageIds.isEmpty) return;

    final allSelected = pageIds.every(_selected.contains);
    if (allSelected) {
      _selected.removeAll(pageIds);
    } else {
      _selected.addAll(pageIds);
    }
    _safeNotify();
  }

  void clearSelection() {
    if (_selected.isEmpty) return;
    _selected.clear();
    _safeNotify();
  }

  Future<void> softDelete(int id) async {
    await _dishRepository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<Dish> save(Dish dish) async {
    final saved = await _dishRepository.save(dish);
    await load();
    return saved;
  }

  Future<void> hardDelete(int id) async {
    await _dishRepository.hardDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _dishRepository.restore(id);
    await load();
  }

  Future<int> deleteSelected() async {
    final count = await _dishRepository.deleteMany(_selected.toList());
    _selected.clear();
    await load();
    return count;
  }

  /// Демонстрационная имитация ошибки загрузки (для проверки состояния Error в UI)
  void simulateError() {
    _status = LoadStatus.error;
    _error = 'Ошибка соединения с сервером кухни (код 503). Проверьте подключение.';
    _safeNotify();
  }
}