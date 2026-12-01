import '../core/exceptions.dart';
import '../data/seed_data.dart';
import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/page_result.dart';
import 'club_member_repository.dart';

class InMemoryClubMemberRepository implements ClubMemberRepository {
  final List<ClubMember> _members = [...seedClubMembers];

  @override
  List<ClubMember> getAllSync({bool includeDeleted = false}) =>
      List.unmodifiable(
        _members.where((m) => includeDeleted || !m.isDeleted),
      );

  @override
  Future<PageResult<ClubMember>> find(ClubMemberQuery q) async {
    await Future.delayed(const Duration(milliseconds: 160));

    var rows =
        _members.where((m) => q.includeDeleted || !m.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (m) =>
                m.fullName.toLowerCase().contains(needle) ||
                m.email.toLowerCase().contains(needle) ||
                m.phone.toLowerCase().contains(needle) ||
                m.card.cardNumber.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.tier != null) {
      rows = rows.where((m) => m.card.tier == q.tier).toList();
    }

    if (q.favoriteRegionId != null) {
      rows = rows
          .where((m) => m.favoriteRegionId == q.favoriteRegionId)
          .toList();
    }

    if (q.onlyActiveCards) {
      rows = rows
          .where((m) => !m.card.isBlocked && !m.card.isExpired)
          .toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'cardNumber' => a.card.cardNumber
            .toLowerCase()
            .compareTo(b.card.cardNumber.toLowerCase()),
        'tier' => a.card.tier.discountPercent
            .compareTo(b.card.tier.discountPercent),
        'expiresAt' => a.card.expiresAt.compareTo(b.card.expiresAt),
        _ => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <ClubMember>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<ClubMember?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 80));
    for (final member in _members) {
      if (member.id == id) return member;
    }
    return null;
  }

  @override
  Future<ClubMember> save(ClubMember member) async {
    await Future.delayed(const Duration(milliseconds: 140));

    final errors = <String, String>{};
    final normalizedEmail = member.email.trim().toLowerCase();
    final normalizedCard = member.card.cardNumber.trim().toUpperCase();

    if (_members.any(
      (m) =>
          m.id != member.id && m.email.trim().toLowerCase() == normalizedEmail,
    )) {
      errors['email'] = 'Резидент с таким адресом почты уже состоит в клубе';
    }

    if (_members.any(
      (m) =>
          m.id != member.id &&
          m.card.cardNumber.trim().toUpperCase() == normalizedCard,
    )) {
      errors['cardNumber'] = 'Клубная карта с таким номером уже выдана';
    }

    if (errors.isNotEmpty) {
      throw FieldValidationException(errors);
    }

    final cleanCard = member.card.copyWith(cardNumber: normalizedCard);

    if (member.id == 0) {
      final nextId = _members.isEmpty
          ? 1
          : _members.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
      final created = ClubMember(
        id: nextId,
        fullName: member.fullName.trim(),
        email: normalizedEmail,
        phone: member.phone.trim(),
        favoriteRegionId: member.favoriteRegionId,
        card: cleanCard,
      );
      _members.add(created);
      return created;
    }

    final idx = _members.indexWhere((m) => m.id == member.id);
    if (idx == -1) throw StateError('Член клуба #${member.id} не найден');
    final updated = member.copyWith(
      fullName: member.fullName.trim(),
      email: normalizedEmail,
      phone: member.phone.trim(),
      favoriteRegionId: member.favoriteRegionId,
      clearFavoriteRegion: member.favoriteRegionId == null,
      card: cleanCard,
    );
    _members[idx] = updated;
    return updated;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _members.indexWhere((m) => m.id == id);
    if (i == -1) throw StateError('Член клуба #$id не найден');
    _members[i] = _members[i].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> hardDelete(int id) async {
    _members.removeWhere((m) => m.id == id);
  }

  @override
  Future<void> restore(int id) async {
    final i = _members.indexWhere((m) => m.id == id);
    if (i == -1) throw StateError('Член клуба #$id не найден');
    _members[i] = _members[i].copyWith(clearDeletedAt: true);
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _members.indexWhere((m) => m.id == id && !m.isDeleted);
      if (i != -1) {
        _members[i] = _members[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    return count;
  }
}