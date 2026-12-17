import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../domain/visit.dart';
import '../domain/visit_outcome.dart';
import '../data/visit_store.dart';

class VisitRepository extends ChangeNotifier {
  VisitRepository(this.store, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  final VisitStore store;
  final DateTime Function() clock;
  List<Visit> _today = const [];
  List<Visit> get today => _today;

  Future<void> refresh() async {
    final now = clock().toLocal();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    _today = await store.between(start, end);
    notifyListeners();
  }

  Future<void> logVisit(
    String shopName,
    VisitOutcome outcome,
    String note,
  ) async {
    await store.insert(
      Visit(
        id: const Uuid().v4(),
        shopName: shopName.trim(),
        outcome: outcome,
        note: note.trim(),
        createdAt: clock(),
      ),
    );
    await refresh();
  }
}
