import 'package:visitslogtest/features/visits/domain/visit.dart';
import 'package:visitslogtest/features/visits/data/visit_store.dart';

class MemoryVisitStore implements VisitStore {
  final Map<String, Visit> visits = {};

  @override
  Future<void> insert(Visit visit) async {
    visits[visit.id] = visit;
  }

  @override
  Future<List<Visit>> between(DateTime start, DateTime end) async =>
      visits.values
          .where(
            (v) => !v.createdAt.isBefore(start) && v.createdAt.isBefore(end),
          )
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<List<Visit>> pending(DateTime now, {bool force = false}) async =>
      visits.values
          .where(
            (v) =>
                !v.isSynced &&
                (force ||
                    v.nextAttemptAt == null ||
                    !v.nextAttemptAt!.isAfter(now)),
          )
          .toList();

  Visit _copy(Visit v, {DateTime? syncedAt, int? attempts, DateTime? next}) =>
      Visit(
        id: v.id,
        shopName: v.shopName,
        outcome: v.outcome,
        note: v.note,
        createdAt: v.createdAt,
        syncedAt: syncedAt ?? v.syncedAt,
        attempts: attempts ?? v.attempts,
        nextAttemptAt: next,
      );

  @override
  Future<void> markSynced(String id, DateTime at) async {
    visits[id] = _copy(visits[id]!, syncedAt: at);
  }

  @override
  Future<void> markFailed(
    String id,
    int attempts,
    DateTime nextAttemptAt,
  ) async {
    visits[id] = _copy(visits[id]!, attempts: attempts, next: nextAttemptAt);
  }
}
