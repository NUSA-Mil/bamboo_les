enum MeasureUnit {
  grams('g', 'г'),
  milliliters('ml', 'мл'),
  pieces('pcs', 'шт.'),
  tablespoons('tbsp', 'ст. л.'),
  teaspoons('tsp', 'ч. л.');

  final String code;
  final String label;

  const MeasureUnit(this.code, this.label);

  static MeasureUnit fromCode(String? code) {
    for (final unit in MeasureUnit.values) {
      if (unit.code == code) return unit;
    }
    return MeasureUnit.grams;
  }
}

class Ingredient {
  final int id;
  final String name;
  final String chineseName;
  final String category; // 'Мясо и птица', 'Специи и соусы', 'Овощи и грибы', 'Бакалея'
  final bool isAllergen;
  final DateTime? deletedAt;

  const Ingredient({
    required this.id,
    required this.name,
    this.chineseName = '',
    required this.category,
    this.isAllergen = false,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Ingredient copyWith({
    String? name,
    String? chineseName,
    String? category,
    bool? isAllergen,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Ingredient(
      id: id,
      name: name ?? this.name,
      chineseName: chineseName ?? this.chineseName,
      category: category ?? this.category,
      isAllergen: isAllergen ?? this.isAllergen,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'chineseName': chineseName,
        'category': category,
        'isAllergen': isAllergen,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name'] as String? ?? '',
        chineseName: json['chineseName'] as String? ?? '',
        category: json['category'] as String? ?? 'Прочее',
        isAllergen: json['isAllergen'] as bool? ?? false,
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.tryParse(json['deletedAt'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ingredient && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Строка состава (техкарты) блюда: связь M:N между Dish и Ingredient с количеством и единицей измерения
class DishIngredientItem {
  final int ingredientId;
  final double amount;
  final MeasureUnit unit;

  const DishIngredientItem({
    required this.ingredientId,
    required this.amount,
    required this.unit,
  });

  DishIngredientItem copyWith({
    int? ingredientId,
    double? amount,
    MeasureUnit? unit,
  }) {
    return DishIngredientItem(
      ingredientId: ingredientId ?? this.ingredientId,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() => {
        'ingredientId': ingredientId,
        'amount': amount,
        'unit': unit.code,
      };

  factory DishIngredientItem.fromJson(Map<String, dynamic> json) =>
      DishIngredientItem(
        ingredientId: (json['ingredientId'] as num?)?.toInt() ?? 0,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        unit: MeasureUnit.fromCode(json['unit'] as String?),
      );
}