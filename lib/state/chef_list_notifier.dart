import 'package:flutter/foundation.dart';

import '../models/chef.dart';
import '../models/chef_query.dart';
import '../models/page_result.dart';
import '../models/region.dart';
import '../repositories/chef_repository.dart';
import '../repositories/dish_repository.dart';
import 'load_status.dart';

class ChefListNotifier extends ChangeNotifier {
  final ChefRepository _chefRepository;
  final DishRepository _dishRepository;

  ChefListNotifier(this._chefRepository, this._dishRepository);

  ChefQuery _query = const ChefQuery();
  PageResult<Chef> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};
  bool _disposed = false;

  ChefQuery get query => _query;
  PageResult<Chef> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

  List<CuisineRegion> get regions => _dishRepository.getRegions();
  CuisineRegion? regionById(int id) => _dishRepository.findRegionById(id);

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
      _result = await _chefRepository.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = 'Не удалось загрузить список шеф-поваров: $e';
      _status = LoadStatus.error;
    }
    _safeNotify();
  }

  Future<void> applyQuery(ChefQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  Future<void> syncWithQuery(ChefQuery urlQuery) async {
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
        _result.items.where((c) => !c.isDeleted).map((c) => c.id).toSet();
    if (pageIds.isEmpty) return;

    final allSelected = pageIds.every(_selected.contains);
    if (allSelected) {
      _selected.removeAll(pageIds);
    } else {
      _selected.addAll(pageIds);
    }
    _safeNotify();
  }

  Future<void> softDelete(int id) async {
    await _chefRepository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  void clearSelection() {
    if (_selected.isEmpty) return;
    _selected.clear();
    _safeNotify();
  }

  Future<Chef> save(Chef chef) async {
    final saved = await _chefRepository.save(chef);
    await load();
    return saved;
  }

  Future<void> hardDelete(int id) async {
    await _chefRepository.hardDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _chefRepository.restore(id);
    await load();
  }

  Future<int> deleteSelected() async {
    final count = await _chefRepository.deleteMany(_selected.toList());
    _selected.clear();
    await load();
    return count;
  }

  void simulateError() {
    _status = LoadStatus.error;
    _error = 'Не удалось получить данные о составе кухни.';
    _safeNotify();
  }
}