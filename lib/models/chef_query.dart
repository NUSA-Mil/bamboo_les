class ChefQuery {
  final String search;
  final int? specialtyRegionId;
  final int? minExperience;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const ChefQuery({
    this.search = '',
    this.specialtyRegionId,
    this.minExperience,
    this.sortField = 'fullName',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  static const _unset = Object();

  ChefQuery copyWith({
    String? search,
    Object? specialtyRegionId = _unset,
    Object? minExperience = _unset,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return ChefQuery(
      search: search ?? this.search,
      specialtyRegionId: specialtyRegionId == _unset
          ? this.specialtyRegionId
          : specialtyRegionId as int?,
      minExperience:
          minExperience == _unset ? this.minExperience : minExperience as int?,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  factory ChefQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'fullName,asc';
    final sortParts = sortRaw.split(',');
    final sortField =
        sortParts.first.isNotEmpty ? sortParts.first : 'fullName';
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    final parsedPage = int.tryParse(params['page'] ?? '') ?? 1;
    final parsedSize = int.tryParse(params['size'] ?? '') ?? 10;
    const allowedSizes = {10, 25, 50};

    return ChefQuery(
      search: params['search'] ?? '',
      specialtyRegionId: int.tryParse(params['regionId'] ?? ''),
      minExperience: int.tryParse(params['minExp'] ?? ''),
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
    if (specialtyRegionId != null) map['regionId'] = '$specialtyRegionId';
    if (minExperience != null) map['minExp'] = '$minExperience';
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
      other is ChefQuery &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          specialtyRegionId == other.specialtyRegionId &&
          minExperience == other.minExperience &&
          sortField == other.sortField &&
          sortAscending == other.sortAscending &&
          page == other.page &&
          size == other.size &&
          includeDeleted == other.includeDeleted;

  @override
  int get hashCode => Object.hash(
        search,
        specialtyRegionId,
        minExperience,
        sortField,
        sortAscending,
        page,
        size,
        includeDeleted,
      );
}