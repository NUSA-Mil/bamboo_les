class IngredientQuery {
  final String search;
  final String? category;
  final bool onlyAllergens;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const IngredientQuery({
    this.search = '',
    this.category,
    this.onlyAllergens = false,
    this.sortField = 'name',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  static const _unset = Object();

  IngredientQuery copyWith({
    String? search,
    Object? category = _unset,
    bool? onlyAllergens,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return IngredientQuery(
      search: search ?? this.search,
      category: category == _unset ? this.category : category as String?,
      onlyAllergens: onlyAllergens ?? this.onlyAllergens,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  factory IngredientQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'name,asc';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isNotEmpty ? sortParts.first : 'name';
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    final parsedPage = int.tryParse(params['page'] ?? '') ?? 1;
    final parsedSize = int.tryParse(params['size'] ?? '') ?? 10;
    const allowedSizes = {10, 25, 50};

    return IngredientQuery(
      search: params['search'] ?? '',
      category: (params['category']?.isNotEmpty ?? false)
          ? params['category']
          : null,
      onlyAllergens: params['allergen'] == 'true',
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
    if (category != null) map['category'] = category!;
    if (onlyAllergens) map['allergen'] = 'true';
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
      other is IngredientQuery &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          category == other.category &&
          onlyAllergens == other.onlyAllergens &&
          sortField == other.sortField &&
          sortAscending == other.sortAscending &&
          page == other.page &&
          size == other.size &&
          includeDeleted == other.includeDeleted;

  @override
  int get hashCode => Object.hash(
        search,
        category,
        onlyAllergens,
        sortField,
        sortAscending,
        page,
        size,
        includeDeleted,
      );
}