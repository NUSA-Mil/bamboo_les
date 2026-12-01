import 'club_member.dart';

class ClubMemberQuery {
  final String search;
  final ClubTier? tier;
  final int? favoriteRegionId;
  final bool onlyActiveCards;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const ClubMemberQuery({
    this.search = '',
    this.tier,
    this.favoriteRegionId,
    this.onlyActiveCards = false,
    this.sortField = 'fullName',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  static const _unset = Object();

  ClubMemberQuery copyWith({
    String? search,
    Object? tier = _unset,
    Object? favoriteRegionId = _unset,
    bool? onlyActiveCards,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return ClubMemberQuery(
      search: search ?? this.search,
      tier: tier == _unset ? this.tier : tier as ClubTier?,
      favoriteRegionId: favoriteRegionId == _unset
          ? this.favoriteRegionId
          : favoriteRegionId as int?,
      onlyActiveCards: onlyActiveCards ?? this.onlyActiveCards,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  factory ClubMemberQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'fullName,asc';
    final sortParts = sortRaw.split(',');
    final sortField =
        sortParts.first.isNotEmpty ? sortParts.first : 'fullName';
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    final parsedPage = int.tryParse(params['page'] ?? '') ?? 1;
    final parsedSize = int.tryParse(params['size'] ?? '') ?? 10;
    const allowedSizes = {10, 25, 50};

    ClubTier? parsedTier;
    if (params['tier'] != null && params['tier']!.isNotEmpty) {
      parsedTier = ClubTier.fromCode(params['tier']);
    }

    return ClubMemberQuery(
      search: params['search'] ?? '',
      tier: parsedTier,
      favoriteRegionId: int.tryParse(params['regionId'] ?? ''),
      onlyActiveCards: params['activeCard'] == 'true',
      sortField: sortField,
      sortAscending: sortAscending,
      page: parsedPage < 1 ? 1 : parsedPage,
      size: allowedSizes.contains(parsedSize) ? parsedSize : 10,
      includeDeleted: params['deleted'] == 'true',
    );
  }

  Map<String, String> toQueryParameters() {
    final map = <String, String>{};
    if (search.trim().isNotEmpty) map['search'] = search.trim();
    if (tier != null) map['tier'] = tier!.code;
    if (favoriteRegionId != null) map['regionId'] = '$favoriteRegionId';
    if (onlyActiveCards) map['activeCard'] = 'true';
    if (sortField != 'fullName' || !sortAscending) {
      map['sort'] = '$sortField,${sortAscending ? 'asc' : 'desc'}';
    }
    if (page > 1) map['page'] = '$page';
    if (size != 10) map['size'] = '$size';
    if (includeDeleted) map['deleted'] = 'true';
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClubMemberQuery &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          tier == other.tier &&
          favoriteRegionId == other.favoriteRegionId &&
          onlyActiveCards == other.onlyActiveCards &&
          sortField == other.sortField &&
          sortAscending == other.sortAscending &&
          page == other.page &&
          size == other.size &&
          includeDeleted == other.includeDeleted;

  @override
  int get hashCode => Object.hash(
        search,
        tier,
        favoriteRegionId,
        onlyActiveCards,
        sortField,
        sortAscending,
        page,
        size,
        includeDeleted,
      );
}