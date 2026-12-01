import 'ingredient.dart';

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
  final int spicinessLevel; // 0..5
  final int price;
  final int weightGrams;
  final bool isVegetarian;
  final String description;
  final List<DishIngredientItem> recipeItems; // Состав блюда (M:N с Ingredient)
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
    this.recipeItems = const [],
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
    List<DishIngredientItem>? recipeItems,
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
      recipeItems: recipeItems ?? this.recipeItems,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'articleCode': articleCode,
        'title': title,
        'originalTitle': originalTitle,
        'regionId': regionId,
        'chefId': chefId,
        'category': category.code,
        'spicinessLevel': spicinessLevel,
        'price': price,
        'weightGrams': weightGrams,
        'isVegetarian': isVegetarian,
        'description': description,
        'recipeItems': recipeItems.map((e) => e.toJson()).toList(),
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Dish.fromJson(Map<String, dynamic> json) => Dish(
        id: (json['id'] as num?)?.toInt() ?? 0,
        articleCode: json['articleCode'] as String? ?? '',
        title: json['title'] as String? ?? '',
        originalTitle: json['originalTitle'] as String? ?? '',
        regionId: (json['regionId'] as num?)?.toInt() ?? 1,
        chefId: (json['chefId'] as num?)?.toInt() ?? 1,
        category: DishCategory.fromCode(json['category'] as String?) ??
            DishCategory.hotMains,
        spicinessLevel: (json['spicinessLevel'] as num?)?.toInt() ?? 0,
        price: (json['price'] as num?)?.toInt() ?? 0,
        weightGrams: (json['weightGrams'] as num?)?.toInt() ?? 0,
        isVegetarian: json['isVegetarian'] as bool? ?? false,
        description: json['description'] as String? ?? '',
        recipeItems: (json['recipeItems'] as List?)
                ?.map(
                  (e) => DishIngredientItem.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.tryParse(json['deletedAt'] as String),
      );
}