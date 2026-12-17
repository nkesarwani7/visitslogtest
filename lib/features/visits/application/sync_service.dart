import 'dart:async';
import 'dart:math';

import '../data/visit_api.dart';
import 'visit_repository.dart';

class SyncService {
  SyncService(this.repository, this.api);
  final VisitRepository repository;
  final VisitApi api;
  Timer? _timer;
  Future<void>? _running;
  bool _requested = false;
  bool _force = false;

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(sync());
    });
    unawaited(sync());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Coalesce concurrent requests and process any newly saved visits afterward.
  Future<void> sync({bool force = false}) {
    _requested = true;
    _force = _force || force;
    return _running ??= _drain().whenComplete(() => _running = null);
  }

  Future<void> _drain() async {
    while (_requested) {
      _requested = false;
      final force = _force;
      _force = false;
      try {
        final store = repository.store;
        final visits = await store.pending(repository.clock(), force: force);
        for (final visit in visits) {
          try {
            await api.send(visit);
          } catch (_) {
            final attempts = visit.attempts + 1;
            final seconds = min(300, 5 * (1 << min(attempts - 1, 6)));
            await store.markFailed(
              visit.id,
              attempts,
              repository.clock().add(Duration(seconds: seconds)),
            );
            continue;
          }
          await store.markSynced(visit.id, repository.clock());
        }
        await repository.refresh();
      } catch (_) {
        // Storage errors leave persisted visits available for the next pass.
      }
    }
  }
}
