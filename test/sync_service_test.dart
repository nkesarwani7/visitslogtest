import 'package:flutter_test/flutter_test.dart';
import 'package:visitslogtest/features/visits/application/sync_service.dart';
import 'package:visitslogtest/features/visits/domain/visit_outcome.dart';
import 'package:visitslogtest/features/visits/application/visit_repository.dart';

import 'memory_visit_store.dart';
import 'test_api.dart';

void main() {
  test('failed visits persist and retry after backoff', () async {
    var now = DateTime(2026, 12, 17, 10);
    final store = MemoryVisitStore();
    final repository = VisitRepository(store, clock: () => now);
    final api = TestApi();
    final sync = SyncService(repository, api);
    await repository.logVisit(
      'Corner Shop',
      VisitOutcome.followUp,
      'Return Friday',
    );

    await sync.sync();
    expect(repository.today.single.isSynced, isFalse);
    expect(repository.today.single.attempts, 1);
    expect(
      repository.today.single.nextAttemptAt,
      now.add(const Duration(seconds: 5)),
    );

    api.offline = false;
    await sync.sync();
    expect(api.calls, 1);
    now = now.add(const Duration(seconds: 5));
    await sync.sync();
    expect(repository.today.single.isSynced, isTrue);
    await sync.sync(force: true);
    expect(api.calls, 2);
    repository.dispose();
  });

  test('concurrent requests do not send a visit twice', () async {
    final store = MemoryVisitStore();
    final repository = VisitRepository(store);
    final api = TestApi()..offline = false;
    final sync = SyncService(repository, api);
    await repository.logVisit('Shop', VisitOutcome.interested, '');
    await Future.wait([sync.sync(), sync.sync(force: true)]);
    expect(api.calls, 1);
    expect(repository.today.single.isSynced, isTrue);
    repository.dispose();
  });
}
