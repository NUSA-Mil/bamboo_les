import 'dish.dart';

class DishQuery {
  final String search;
  final int? regionId;
  final int? chefId;
  final DishCategory? category;
  final int? maxSpiciness;
  final int? priceFrom;
  final int? priceTo;
  final bool onlyVegetarian;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const DishQuery({
    this.search = '',
    this.regionId,
    this.chefId,
    this.category,
    this.maxSpiciness,
    this.priceFrom,
    this.priceTo,
    this.onlyVegetarian = false,
    this.sortField = 'title',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  static const _unset = Object();

  DishQuery copyWith({
    String? search,
    Object? regionId = _unset,
    Object? chefId = _unset,
    Object? category = _unset,
    Object? maxSpiciness = _unset,
    Object? priceFrom = _unset,
    Object? priceTo = _unset,
    bool? onlyVegetarian,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return DishQuery(
      search: search ?? this.search,
      regionId: regionId == _unset ? this.regionId : regionId as int?,
      chefId: chefId == _unset ? this.chefId : chefId as int?,
      category: category == _unset ? this.category : category as DishCategory?,
      maxSpiciness:
          maxSpiciness == _unset ? this.maxSpiciness : maxSpiciness as int?,
      priceFrom: priceFrom == _unset ? this.priceFrom : priceFrom as int?,
      priceTo: priceTo == _unset ? this.priceTo : priceTo as int?,
      onlyVegetarian: onlyVegetarian ?? this.onlyVegetarian,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  /// Восстановление состояния из queryParameters адресной строки браузера
  factory DishQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'title,asc';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isNotEmpty ? sortParts.first : 'title';
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    final parsedPage = int.tryParse(params['page'] ?? '') ?? 1;
    final parsedSize = int.tryParse(params['size'] ?? '') ?? 10;
    const allowedSizes = {10, 25, 50};

    return DishQuery(
      search: params['search'] ?? '',
      regionId: int.tryParse(params['regionId'] ?? ''),
      chefId: int.tryParse(params['chefId'] ?? ''),
      category: DishCategory.fromCode(params['category']),
      maxSpiciness: int.tryParse(params['maxSpice'] ?? ''),
      priceFrom: int.tryParse(params['priceFrom'] ?? ''),
      priceTo: int.tryParse(params['priceTo'] ?? ''),
      onlyVegetarian: params['veg'] == 'true',
      sortField: sortField,
      sortAscending: sortAscending,
      page: parsedPage < 1 ? 1 : parsedPage,
      size: allowedSizes.contains(parsedSize) ? parsedSize : 10,
      includeDeleted: params['deleted'] == 'true',
    );
  }

  /// Сериализация в queryParameters (значения по умолчанию опускаются для чистоты URL)
  Map<String, String> toQueryParameters() {
    final map = <String, String>{};
    if (search.trim().isNotEmpty) map['search'] = search.trim();
    if (regionId != null) map['regionId'] = '$regionId';
    if (chefId != null) map['chefId'] = '$chefId';
    if (category != null) map['category'] = category!.code;
    if (maxSpiciness != null) map['maxSpice'] = '$maxSpiciness';
    if (priceFrom != null) map['priceFrom'] = '$priceFrom';
    if (priceTo != null) map['priceTo'] = '$priceTo';
    if (onlyVegetarian) map['veg'] = 'true';
    if (sortField != 'title' || !sortAscending) {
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
      other is DishQuery &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          regionId == other.regionId &&
          chefId == other.chefId &&
          category == other.category &&
          maxSpiciness == other.maxSpiciness &&
          priceFrom == other.priceFrom &&
          priceTo == other.priceTo &&
          onlyVegetarian == other.onlyVegetarian &&
          sortField == other.sortField &&
          sortAscending == other.sortAscending &&
          page == other.page &&
          size == other.size &&
          includeDeleted == other.includeDeleted;

  @override
  int get hashCode => Object.hash(
        search,
        regionId,
        chefId,
        category,
        maxSpiciness,
        priceFrom,
        priceTo,
        onlyVegetarian,
        sortField,
        sortAscending,
        page,
        size,
        includeDeleted,
      );
}