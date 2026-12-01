import 'package:flutter/foundation.dart';

import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/page_result.dart';
import '../models/region.dart';
import '../repositories/club_member_repository.dart';
import '../repositories/region_repository.dart';
import 'load_status.dart';

class ClubMemberListNotifier extends ChangeNotifier {
  final ClubMemberRepository _memberRepository;
  final RegionRepository _regionRepository;

  ClubMemberListNotifier(this._memberRepository, this._regionRepository);

  ClubMemberQuery _query = const ClubMemberQuery();
  PageResult<ClubMember> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};
  bool _disposed = false;

  ClubMemberQuery get query => _query;
  PageResult<ClubMember> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

  List<CuisineRegion> get regions => _regionRepository.getAllSync();
  CuisineRegion? regionById(int? id) =>
      id == null ? null : _regionRepository.findByIdSync(id);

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
      _result = await _memberRepository.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = 'Не удалось загрузить реестр членов клуба: $e';
      _status = LoadStatus.error;
    }
    _safeNotify();
  }

  Future<void> applyQuery(ClubMemberQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  Future<void> syncWithQuery(ClubMemberQuery urlQuery) async {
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
        _result.items.where((m) => !m.isDeleted).map((m) => m.id).toSet();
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

  Future<ClubMember> save(ClubMember member) async {
    final saved = await _memberRepository.save(member);
    await load();
    return saved;
  }

  Future<void> softDelete(int id) async {
    await _memberRepository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> hardDelete(int id) async {
    await _memberRepository.hardDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _memberRepository.restore(id);
    await load();
  }

  Future<int> deleteSelected() async {
    final count = await _memberRepository.deleteMany(_selected.toList());
    _selected.clear();
    await load();
    return count;
  }

  void simulateError() {
    _status = LoadStatus.error;
    _error = 'Не удалось загрузить базу резидентов клуба.';
    _safeNotify();
  }
}