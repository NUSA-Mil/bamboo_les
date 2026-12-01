import '../core/exceptions.dart';
import '../data/seed_data.dart';
import '../models/chef.dart';
import '../models/dish.dart';
import '../models/page_result.dart';
import '../models/region.dart';
import '../models/region_query.dart';
import 'region_repository.dart';

class InMemoryRegionRepository implements RegionRepository {
  final List<CuisineRegion> _regions = [...seedRegions];
  final List<Dish> Function()? _dishesProvider;
  final List<Chef> Function()? _chefsProvider;

  InMemoryRegionRepository({
    List<Dish> Function()? dishesProvider,
    List<Chef> Function()? chefsProvider,
  })  : _dishesProvider = dishesProvider,
        _chefsProvider = chefsProvider;

  @override
  List<CuisineRegion> getAllSync({bool includeDeleted = false}) =>
      List.unmodifiable(
        _regions.where((r) => includeDeleted || !r.isDeleted),
      );

  @override
  CuisineRegion? findByIdSync(int id) {
    for (final region in _regions) {
      if (region.id == id) return region;
    }
    return null;
  }

  @override
  Future<PageResult<CuisineRegion>> find(RegionQuery q) async {
    await Future.delayed(const Duration(milliseconds: 140));

    var rows =
        _regions.where((r) => q.includeDeleted || !r.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (r) =>
                r.name.toLowerCase().contains(needle) ||
                r.chineseName.toLowerCase().contains(needle) ||
                r.code.toLowerCase().contains(needle),
          )
          .toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'code' => a.code.toLowerCase().compareTo(b.code.toLowerCase()),
        'id' => a.id.compareTo(b.id),
        _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <CuisineRegion>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<CuisineRegion?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 80));
    return findByIdSync(id);
  }

  @override
  Future<CuisineRegion> save(CuisineRegion region) async {
    await Future.delayed(const Duration(milliseconds: 140));

    final normalizedCode = region.code.trim().toLowerCase();
    final duplicateCode = _regions.any(
      (r) => r.id != region.id && r.code.trim().toLowerCase() == normalizedCode,
    );
    if (duplicateCode) {
      throw const FieldValidationException({
        'code': 'Регион с таким символьным кодом уже существует',
      });
    }

    if (region.id == 0) {
      final nextId = _regions.isEmpty
          ? 1
          : _regions.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1;
      final created = CuisineRegion(
        id: nextId,
        code: normalizedCode,
        name: region.name.trim(),
        chineseName: region.chineseName.trim(),
        description: region.description.trim(),
      );
      _regions.add(created);
      return created;
    }

    final idx = _regions.indexWhere((r) => r.id == region.id);
    if (idx == -1) throw StateError('Регион #${region.id} не найден');
    final updated = region.copyWith(
      code: normalizedCode,
      name: region.name.trim(),
      chineseName: region.chineseName.trim(),
      description: region.description.trim(),
    );
    _regions[idx] = updated;
    return updated;
  }

  void _ensureCanDelete(int regionId) {
    final dishesCount = _dishesProvider
            ?.call()
            .where((d) => d.regionId == regionId)
            .length ??
        0;
    final chefsCount = _chefsProvider
            ?.call()
            .where((c) => c.specialtyRegionId == regionId)
            .length ??
        0;

    if (dishesCount > 0 || chefsCount > 0) {
      throw EntityInUseException(
        'Невозможно удалить регион: к нему привязаны блюда ($dishesCount шт.) и шеф-повара ($chefsCount чел.).',
      );
    }
  }

  @override
  Future<void> softDelete(int id) async {
    _ensureCanDelete(id);
    final i = _regions.indexWhere((r) => r.id == id);
    if (i == -1) throw StateError('Регион #$id не найден');
    _regions[i] = _regions[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> hardDelete(int id) async {
    _ensureCanDelete(id);
    _regions.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> restore(int id) async {
    final i = _regions.indexWhere((r) => r.id == id);
    if (i == -1) throw StateError('Регион #$id не найден');
    _regions[i] = _regions[i].copyWith(clearDeletedAt: true);
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    for (final id in ids) {
      _ensureCanDelete(id);
    }
    var count = 0;
    for (final id in ids) {
      final i = _regions.indexWhere((r) => r.id == id && !r.isDeleted);
      if (i != -1) {
        _regions[i] = _regions[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    return count;
  }
}