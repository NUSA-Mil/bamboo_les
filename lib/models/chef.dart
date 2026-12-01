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

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'hometown': hometown,
        'specialtyRegionId': specialtyRegionId,
        'rank': rank,
        'experienceYears': experienceYears,
        'bio': bio,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Chef.fromJson(Map<String, dynamic> json) => Chef(
        id: (json['id'] as num?)?.toInt() ?? 0,
        fullName: json['fullName'] as String? ?? '',
        hometown: json['hometown'] as String? ?? '',
        specialtyRegionId: (json['specialtyRegionId'] as num?)?.toInt() ?? 1,
        rank: json['rank'] as String? ?? '',
        experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
        bio: json['bio'] as String? ?? '',
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.tryParse(json['deletedAt'] as String),
      );
}