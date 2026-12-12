enum Measure { piece, box, pack }

enum ActionType { incoming, outgoing, recount }

enum StockError { amount, negative, tooLarge, reason }

class InvalidMovement implements Exception {
  const InvalidMovement(this.error);
  final StockError error;
}

class Movement {
  const Movement({
    required this.type,
    required this.before,
    required this.after,
    required this.previousUnit,
    required this.unit,
    required this.reason,
    required this.timestamp,
  });
  final ActionType type;
  final int before, after;
  final Measure previousUnit, unit;
  final String reason;
  final DateTime timestamp;

  static int result(ActionType type, int before, int amount) {
    if (amount < 0 || (type != ActionType.recount && amount == 0)) {
      throw const InvalidMovement(StockError.amount);
    }
    final after = switch (type) {
      ActionType.incoming => before + amount,
      ActionType.outgoing => before - amount,
      ActionType.recount => amount,
    };
    if (after < 0) throw const InvalidMovement(StockError.negative);
    if (after > 999999999) throw const InvalidMovement(StockError.tooLarge);
    return after;
  }

  factory Movement.record({
    required ActionType type,
    required int before,
    required int amount,
    required String reason,
    required Measure unit,
    Measure? previousUnit,
  }) {
    if (reason.trim().isEmpty) throw const InvalidMovement(StockError.reason);
    return Movement(
      type: type,
      before: before,
      after: result(type, before, amount),
      reason: reason.trim(),
      unit: unit,
      previousUnit: previousUnit ?? unit,
      timestamp: DateTime.now().toUtc(),
    );
  }
}
