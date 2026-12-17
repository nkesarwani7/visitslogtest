import 'visit_outcome.dart';

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.syncedAt,
    this.attempts = 0,
    this.nextAttemptAt,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime createdAt;
  final DateTime? syncedAt;
  final int attempts;
  final DateTime? nextAttemptAt;

  bool get isSynced => syncedAt != null;

  Map<String, Object?> toMap() => {
    'id': id,
    'shop_name': shopName,
    'outcome': outcome.name,
    'note': note,
    'created_at': createdAt.millisecondsSinceEpoch,
    'synced_at': syncedAt?.millisecondsSinceEpoch,
    'attempts': attempts,
    'next_attempt_at': nextAttemptAt?.millisecondsSinceEpoch,
  };

  factory Visit.fromMap(Map<String, Object?> map) {
    DateTime? date(String key) => map[key] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(map[key] as int);
    return Visit(
      id: map['id'] as String,
      shopName: map['shop_name'] as String,
      outcome: VisitOutcome.values.byName(map['outcome'] as String),
      note: map['note'] as String,
      createdAt: date('created_at')!,
      syncedAt: date('synced_at'),
      attempts: map['attempts'] as int,
      nextAttemptAt: date('next_attempt_at'),
    );
  }
}
