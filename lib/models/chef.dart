class Chef {
  final int id;
  final String fullName;
  final String hometown;
  final int specialtyRegionId;
  final String rank;
  final int experienceYears;
  final String bio;
  final DateTime? deletedAt;

  const Chef({
    required this.id,
    required this.fullName,
    required this.hometown,
    required this.specialtyRegionId,
    required this.rank,
    required this.experienceYears,
    this.bio = '',
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Chef copyWith({
    String? fullName,
    String? hometown,
    int? specialtyRegionId,
    String? rank,
    int? experienceYears,
    String? bio,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Chef(
      id: id,
      fullName: fullName ?? this.fullName,
      hometown: hometown ?? this.hometown,
      specialtyRegionId: specialtyRegionId ?? this.specialtyRegionId,
      rank: rank ?? this.rank,
      experienceYears: experienceYears ?? this.experienceYears,
      bio: bio ?? this.bio,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}