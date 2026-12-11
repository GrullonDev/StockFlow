enum MovementType { opening, stockIn, stockOut, adjustment }

class StockMovement {
  const StockMovement({
    required this.id,
    required this.businessId,
    required this.productId,
    required this.type,
    required this.delta,
    this.reason = '',
    required this.actorUid,
    this.operationId,
    required this.timestamp,
  });

  final String id;
  final String businessId;
  final String productId;
  final MovementType type;
  final int delta;
  final String reason;
  final String actorUid;
  final String? operationId;
  final DateTime timestamp;

  factory StockMovement.fromJson(Map<String, dynamic> json) => StockMovement(
    id: json['id'] as String,
    businessId: json['businessId'] as String,
    productId: json['productId'] as String,
    type: MovementType.values.firstWhere((e) => e.name == json['type']),
    delta: json['delta'] as int,
    reason: json['reason'] as String? ?? '',
    actorUid: json['actorUid'] as String,
    operationId: json['operationId'] as String?,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'businessId': businessId,
    'productId': productId,
    'type': type.name,
    'delta': delta,
    'reason': reason,
    'actorUid': actorUid,
    'operationId': operationId,
    'timestamp': timestamp.toIso8601String(),
  };
}
