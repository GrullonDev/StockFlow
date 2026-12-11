class Business {
  const Business({
    required this.id,
    required this.name,
    this.locale = 'es',
    this.currency = 'GTQ',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String locale;
  final String currency;
  final DateTime createdAt;
  final DateTime updatedAt;

  Business copyWith({
    String? id,
    String? name,
    String? locale,
    String? currency,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Business(
    id: id ?? this.id,
    name: name ?? this.name,
    locale: locale ?? this.locale,
    currency: currency ?? this.currency,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory Business.fromJson(Map<String, dynamic> json) => Business(
    id: json['id'] as String,
    name: json['name'] as String,
    locale: json['locale'] as String? ?? 'es',
    currency: json['currency'] as String? ?? 'GTQ',
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'locale': locale,
    'currency': currency,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
