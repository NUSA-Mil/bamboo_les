enum DishCategory {
  coldAppetizers('cold', 'Холодные закуски'),
  hotMains('hot', 'Горячие блюда'),
  soups('soups', 'Супы'),
  dimSum('dimsum', 'Димсамы и выпечка'),
  noodlesAndRice('noodles', 'Лапша и рис');

  final String code;
  final String label;

  const DishCategory(this.code, this.label);

  static DishCategory? fromCode(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final value in DishCategory.values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

class Dish {
  final int id;
  final String articleCode;
  final String title;
  final String originalTitle;
  final int regionId;
  final int chefId;
  final DishCategory category;
  final int spicinessLevel; // от 0 до 5
  final int price; // в рублях
  final int weightGrams;
  final bool isVegetarian;
  final String description;
  final DateTime? deletedAt;

  const Dish({
    required this.id,
    required this.articleCode,
    required this.title,
    required this.originalTitle,
    required this.regionId,
    required this.chefId,
    required this.category,
    required this.spicinessLevel,
    required this.price,
    required this.weightGrams,
    this.isVegetarian = false,
    this.description = '',
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Dish copyWith({
    String? articleCode,
    String? title,
    String? originalTitle,
    int? regionId,
    int? chefId,
    DishCategory? category,
    int? spicinessLevel,
    int? price,
    int? weightGrams,
    bool? isVegetarian,
    String? description,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Dish(
      id: id,
      articleCode: articleCode ?? this.articleCode,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      regionId: regionId ?? this.regionId,
      chefId: chefId ?? this.chefId,
      category: category ?? this.category,
      spicinessLevel: spicinessLevel ?? this.spicinessLevel,
      price: price ?? this.price,
      weightGrams: weightGrams ?? this.weightGrams,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      description: description ?? this.description,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}