import '../core/exceptions.dart';
import '../data/seed_data.dart';
import '../models/chef.dart';
import '../models/chef_query.dart';
import '../models/dish.dart';
import '../models/page_result.dart';
import 'chef_repository.dart';

class InMemoryChefRepository implements ChefRepository {
  final List<Chef> _chefs = [...seedChefs];
  final List<Dish> Function()? _dishesProvider;

  InMemoryChefRepository({
    List<Dish> Function()? dishesProvider,
  }) : _dishesProvider = dishesProvider;

  @override
  List<Chef> getAllSync({bool includeDeleted = false}) =>
      List.unmodifiable(_chefs.where((c) => includeDeleted || !c.isDeleted));

  @override
  Chef? findByIdSync(int id) {
    for (final chef in _chefs) {
      if (chef.id == id) return chef;
    }
    return null;
  }

  @override
  Future<PageResult<Chef>> find(ChefQuery q) async {
    await Future.delayed(const Duration(milliseconds: 220));

    var rows = _chefs.where((c) => q.includeDeleted || !c.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (c) =>
                c.fullName.toLowerCase().contains(needle) ||
                c.hometown.toLowerCase().contains(needle) ||
                c.rank.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.specialtyRegionId != null) {
      rows = rows
          .where((c) => c.specialtyRegionId == q.specialtyRegionId)
          .toList();
    }

    if (q.minExperience != null) {
      rows = rows
          .where((c) => c.experienceYears >= q.minExperience!)
          .toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'experience' => a.experienceYears.compareTo(b.experienceYears),
        'hometown' =>
          a.hometown.toLowerCase().compareTo(b.hometown.toLowerCase()),
        'rank' => a.rank.toLowerCase().compareTo(b.rank.toLowerCase()),
        _ => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Chef>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<Chef?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return findByIdSync(id);
  }

  @override
  Future<Chef> save(Chef chef) async {
    await Future.delayed(const Duration(milliseconds: 140));

    if (chef.id == 0) {
      final nextId = _chefs.isEmpty
          ? 1
          : _chefs.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;
      final created = Chef(
        id: nextId,
        fullName: chef.fullName.trim(),
        hometown: chef.hometown.trim(),
        specialtyRegionId: chef.specialtyRegionId,
        rank: chef.rank.trim(),
        experienceYears: chef.experienceYears,
        bio: chef.bio.trim(),
      );
      _chefs.add(created);
      return created;
    }

    final idx = _chefs.indexWhere((c) => c.id == chef.id);
    if (idx == -1) throw StateError('Шеф-повар #${chef.id} не найден');
    final updated = chef.copyWith(
      fullName: chef.fullName.trim(),
      hometown: chef.hometown.trim(),
      specialtyRegionId: chef.specialtyRegionId,
      rank: chef.rank.trim(),
      experienceYears: chef.experienceYears,
      bio: chef.bio.trim(),
    );
    _chefs[idx] = updated;
    return updated;
  }

  void _ensureCanDelete(int chefId) {
    final dishesCount =
        _dishesProvider?.call().where((d) => d.chefId == chefId).length ?? 0;
    if (dishesCount > 0) {
      throw EntityInUseException(
        'Невозможно удалить шеф-повара: за ним закреплены блюда в меню ($dishesCount шт.).',
      );
    }
  }

  @override
  Future<void> softDelete(int id) async {
    _ensureCanDelete(id);
    final i = _chefs.indexWhere((c) => c.id == id);
    if (i == -1) throw StateError('Шеф-повар #$id не найден');
    _chefs[i] = _chefs[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> hardDelete(int id) async {
    _ensureCanDelete(id);
    _chefs.removeWhere((c) => c.id == id);
  }

  @override
  Future<void> restore(int id) async {
    final i = _chefs.indexWhere((c) => c.id == id);
    if (i == -1) throw StateError('Шеф-повар #$id не найден');
    _chefs[i] = _chefs[i].copyWith(clearDeletedAt: true);
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    for (final id in ids) {
      _ensureCanDelete(id);
    }
    var count = 0;
    for (final id in ids) {
      final i = _chefs.indexWhere((c) => c.id == id && !c.isDeleted);
      if (i != -1) {
        _chefs[i] = _chefs[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    return count;
  }
}