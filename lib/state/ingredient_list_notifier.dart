import 'package:flutter/foundation.dart';

import '../models/ingredient.dart';
import '../models/ingredient_query.dart';
import '../models/page_result.dart';
import '../repositories/ingredient_repository.dart';
import 'load_status.dart';

class IngredientListNotifier extends ChangeNotifier {
  final IngredientRepository _ingredientRepository;

  IngredientListNotifier(this._ingredientRepository);

  IngredientQuery _query = const IngredientQuery();
  PageResult<Ingredient> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};
  bool _disposed = false;

  IngredientQuery get query => _query;
  PageResult<Ingredient> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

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
      _result = await _ingredientRepository.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = 'Не удалось загрузить справочник ингредиентов: $e';
      _status = LoadStatus.error;
    }
    _safeNotify();
  }

  Future<void> applyQuery(IngredientQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  Future<void> syncWithQuery(IngredientQuery urlQuery) async {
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
        _result.items.where((i) => !i.isDeleted).map((i) => i.id).toSet();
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

  Future<Ingredient> save(Ingredient ingredient) async {
    final saved = await _ingredientRepository.save(ingredient);
    await load();
    return saved;
  }

  Future<void> softDelete(int id) async {
    await _ingredientRepository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> hardDelete(int id) async {
    await _ingredientRepository.hardDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _ingredientRepository.restore(id);
    await load();
  }

  Future<int> deleteSelected() async {
    final count = await _ingredientRepository.deleteMany(_selected.toList());
    _selected.clear();
    await load();
    return count;
  }

  void simulateError() {
    _status = LoadStatus.error;
    _error = 'Ошибка доступа к базе продуктов и специй.';
    _safeNotify();
  }
}