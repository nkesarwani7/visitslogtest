import '../domain/visit.dart';
import 'visit_api.dart';

/// An in-process endpoint. Stable visit IDs make repeated sends idempotent.
class FakeVisitApi implements VisitApi {
  bool offline = false;
  final Map<String, Visit> received = {};

  @override
  Future<void> send(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (offline) throw StateError('Simulated network unavailable');
    received.putIfAbsent(visit.id, () => visit);
  }
}
