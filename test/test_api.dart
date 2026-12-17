import 'package:visitslogtest/features/visits/data/visit_api.dart';
import 'package:visitslogtest/features/visits/domain/visit.dart';

class TestApi implements VisitApi {
  bool offline = true;
  int calls = 0;
  @override
  Future<void> send(Visit visit) async {
    calls++;
    if (offline) throw StateError('offline');
  }
}
