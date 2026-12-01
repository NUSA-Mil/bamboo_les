enum ClubTier {
  bamboo('bamboo', 'Бамбуковый (Базовый)', 5),
  gold('gold', 'Золотой дракон', 10),
  jade('jade', 'Нефритовый (VIP)', 15);

  final String code;
  final String label;
  final int discountPercent;

  const ClubTier(this.code, this.label, this.discountPercent);

  static ClubTier fromCode(String? code) {
    for (final tier in ClubTier.values) {
      if (tier.code == code) return tier;
    }
    return ClubTier.bamboo;
  }
}

/// Клубная карта резидента (связь 1:1 с ClubMember, редактируется вложенной группой полей)
class ClubCard {
  final String cardNumber; // формат BF-XXXX
  final ClubTier tier;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final bool isBlocked;

  const ClubCard({
    required this.cardNumber,
    required this.tier,
    required this.issuedAt,
    required this.expiresAt,
    this.isBlocked = false,
  });

  bool get isExpired => expiresAt.isBefore(DateTime.now());

  ClubCard copyWith({
    String? cardNumber,
    ClubTier? tier,
    DateTime? issuedAt,
    DateTime? expiresAt,
    bool? isBlocked,
  }) {
    return ClubCard(
      cardNumber: cardNumber ?? this.cardNumber,
      tier: tier ?? this.tier,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  Map<String, dynamic> toJson() => {
        'cardNumber': cardNumber,
        'tier': tier.code,
        'issuedAt': issuedAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'isBlocked': isBlocked,
      };

  factory ClubCard.fromJson(Map<String, dynamic> json) => ClubCard(
        cardNumber: json['cardNumber'] as String? ?? 'BF-0000',
        tier: ClubTier.fromCode(json['tier'] as String?),
        issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ??
            DateTime(2025, 1, 1),
        expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
            DateTime(2027, 1, 1),
        isBlocked: json['isBlocked'] as bool? ?? false,
      );
}

/// Член закрытого клуба ресторана «Бамбуковый Лес»
class ClubMember {
  final int id;
  final String fullName;
  final String email; // уникальное поле
  final String phone;
  final int? favoriteRegionId;
  final ClubCard card; // 1:1
  final DateTime? deletedAt;

  const ClubMember({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.favoriteRegionId,
    required this.card,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  ClubMember copyWith({
    String? fullName,
    String? email,
    String? phone,
    int? favoriteRegionId,
    bool clearFavoriteRegion = false,
    ClubCard? card,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return ClubMember(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      favoriteRegionId: clearFavoriteRegion
          ? null
          : (favoriteRegionId ?? this.favoriteRegionId),
      card: card ?? this.card,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'favoriteRegionId': favoriteRegionId,
        'card': card.toJson(),
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory ClubMember.fromJson(Map<String, dynamic> json) => ClubMember(
        id: (json['id'] as num?)?.toInt() ?? 0,
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        favoriteRegionId: (json['favoriteRegionId'] as num?)?.toInt(),
        card: json['card'] is Map<String, dynamic>
            ? ClubCard.fromJson(json['card'] as Map<String, dynamic>)
            : ClubCard.fromJson(const {}),
        deletedAt: json['deletedAt'] == null
            ? null
            : DateTime.tryParse(json['deletedAt'] as String),
      );
}