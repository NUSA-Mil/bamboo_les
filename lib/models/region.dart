class CuisineRegion {
  final int id;
  final String code;
  final String name;
  final String chineseName;
  final String description;

  const CuisineRegion({
    required this.id,
    required this.code,
    required this.name,
    required this.chineseName,
    required this.description,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CuisineRegion &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}