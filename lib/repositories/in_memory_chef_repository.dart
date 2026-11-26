import '../data/seed_data.dart';
import '../models/chef.dart';
import '../models/chef_query.dart';
import '../models/page_result.dart';
import 'chef_repository.dart';

class InMemoryChefRepository implements ChefRepository {
  final List<Chef> _chefs = [...seedChefs];

  @override
  List<Chef> getAllSync() =>
      List.unmodifiable(_chefs.where((c) => !c.isDeleted));

  @override
  Future<PageResult<Chef>> find(ChefQuery q) async {
    await Future.delayed(const Duration(milliseconds: 220));

    var rows = _chefs.where((c) => q.includeDeleted || !c.isDeleted).toList();

    // Поиск по ФИО, родному городу/провинции и разряду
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

    // Фильтр по региону специализации
    if (q.specialtyRegionId != null) {
      rows = rows
          .where((c) => c.specialtyRegionId == q.specialtyRegionId)
          .toList();
    }

    // Фильтр по минимальному стажу
    if (q.minExperience != null) {
      rows = rows
          .where((c) => c.experienceYears >= q.minExperience!)
          .toList();
    }

    // Сортировка по 3+ полям: fullName, hometown, experience, rank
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
    for (final chef in _chefs) {
      if (chef.id == id) return chef;
    }
    return null;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _chefs.indexWhere((c) => c.id == id);
    if (i == -1) throw StateError('Шеф-повар #$id не найден');
    _chefs[i] = _chefs[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> hardDelete(int id) async {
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