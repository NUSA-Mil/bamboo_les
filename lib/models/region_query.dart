class RegionQuery {
  final String search;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const RegionQuery({
    this.search = '',
    this.sortField = 'name',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  RegionQuery copyWith({
    String? search,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return RegionQuery(
      search: search ?? this.search,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  factory RegionQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'name,asc';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isNotEmpty ? sortParts.first : 'name';
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    final parsedPage = int.tryParse(params['page'] ?? '') ?? 1;
    final parsedSize = int.tryParse(params['size'] ?? '') ?? 10;
    const allowedSizes = {10, 25, 50};

    return RegionQuery(
      search: params['search'] ?? '',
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
    if (sortField != 'name' || !sortAscending) {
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
      other is RegionQuery &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          sortField == other.sortField &&
          sortAscending == other.sortAscending &&
          page == other.page &&
          size == other.size &&
          includeDeleted == other.includeDeleted;

  @override
  int get hashCode => Object.hash(
        search,
        sortField,
        sortAscending,
        page,
        size,
        includeDeleted,
      );
}