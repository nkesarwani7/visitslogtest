import '../domain/visit.dart';

abstract interface class VisitStore {
  Future<void> insert(Visit visit);
  Future<List<Visit>> between(DateTime start, DateTime end);
  Future<List<Visit>> pending(DateTime now, {bool force = false});
  Future<void> markSynced(String id, DateTime at);
  Future<void> markFailed(String id, int attempts, DateTime nextAttemptAt);
}
