class Product {
  const Product({
    required this.id,
    required this.businessId,
    required this.name,
    this.description = '',
    this.categoryId,
    this.sku,
    this.priceMinorUnits,
    this.currency = 'GTQ',
    this.photoUrls = const [],
    this.stockOnHand = 0,
    this.lowStockThreshold = 5,
    this.active = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String businessId;
  final String name;
  final String description;
  final String? categoryId;
  final String? sku;
  final int? priceMinorUnits;
  final String currency;
  final List<String> photoUrls;
  final int stockOnHand;
  final int lowStockThreshold;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isLowStock => stockOnHand <= lowStockThreshold;

  Product copyWith({
    String? id,
    String? businessId,
    String? name,
    String? description,
    String? categoryId,
    String? sku,
    int? priceMinorUnits,
    String? currency,
    List<String>? photoUrls,
    int? stockOnHand,
    int? lowStockThreshold,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Product(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    name: name ?? this.name,
    description: description ?? this.description,
    categoryId: categoryId ?? this.categoryId,
    sku: sku ?? this.sku,
    priceMinorUnits: priceMinorUnits ?? this.priceMinorUnits,
    currency: currency ?? this.currency,
    photoUrls: photoUrls ?? this.photoUrls,
    stockOnHand: stockOnHand ?? this.stockOnHand,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    businessId: json['businessId'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    categoryId: json['categoryId'] as String?,
    sku: json['sku'] as String?,
    priceMinorUnits: json['priceMinorUnits'] as int?,
    currency: json['currency'] as String? ?? 'GTQ',
    photoUrls: (json['photoUrls'] as List<dynamic>?)?.cast<String>() ?? const [],
    stockOnHand: json['stockOnHand'] as int? ?? 0,
    lowStockThreshold: json['lowStockThreshold'] as int? ?? 5,
    active: json['active'] as bool? ?? true,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'businessId': businessId,
    'name': name,
    'description': description,
    'categoryId': categoryId,
    'sku': sku,
    'priceMinorUnits': priceMinorUnits,
    'currency': currency,
    'photoUrls': photoUrls,
    'stockOnHand': stockOnHand,
    'lowStockThreshold': lowStockThreshold,
    'active': active,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
