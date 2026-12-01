import 'package:flutter/foundation.dart';

import '../models/page_result.dart';
import '../models/region.dart';
import '../models/region_query.dart';
import '../repositories/region_repository.dart';
import 'load_status.dart';

class RegionListNotifier extends ChangeNotifier {
  final RegionRepository _regionRepository;

  RegionListNotifier(this._regionRepository);

  RegionQuery _query = const RegionQuery();
  PageResult<CuisineRegion> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};
  bool _disposed = false;

  RegionQuery get query => _query;
  PageResult<CuisineRegion> get result => _result;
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
      _result = await _regionRepository.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = 'Не удалось загрузить справочник регионов: $e';
      _status = LoadStatus.error;
    }
    _safeNotify();
  }

  Future<void> applyQuery(RegionQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  Future<void> syncWithQuery(RegionQuery urlQuery) async {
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
        _result.items.where((r) => !r.isDeleted).map((r) => r.id).toSet();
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

  Future<CuisineRegion> save(CuisineRegion region) async {
    final saved = await _regionRepository.save(region);
    await load();
    return saved;
  }

  Future<void> softDelete(int id) async {
    await _regionRepository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> hardDelete(int id) async {
    await _regionRepository.hardDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _regionRepository.restore(id);
    await load();
  }

  Future<int> deleteSelected() async {
    final count = await _regionRepository.deleteMany(_selected.toList());
    _selected.clear();
    await load();
    return count;
  }

  void simulateError() {
    _status = LoadStatus.error;
    _error = 'Не удалось загрузить справочник регионов кухни.';
    _safeNotify();
  }
}