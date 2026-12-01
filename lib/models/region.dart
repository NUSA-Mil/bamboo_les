class CuisineRegion {
  final int id;
  final String code;
  final String name;
  final String chineseName;
  final String description;
  final DateTime? deletedAt;

  const CuisineRegion({
    required this.id,
    required this.code,
    required this.name,
    required this.chineseName,
    required this.description,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  CuisineRegion copyWith({
    String? code,
    String? name,
    String? chineseName,
    String? description,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return CuisineRegion(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      chineseName: chineseName ?? this.chineseName,
      description: description ?? this.description,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'chineseName': chineseName,
        'description': description,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory CuisineRegion.fromJson(Map<String, dynamic> json) => CuisineRegion(
        id: (json['id'] as num?)?.toInt() ?? 0,
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
        chineseName: json['chineseName'] as String? ?? '',
        description: json['description'] as String? ?? '',
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.tryParse(json['deletedAt'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CuisineRegion &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}