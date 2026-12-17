import 'package:material_ui/material_ui.dart';

import '../features/visits/application/sync_service.dart';
import '../features/visits/application/visit_repository.dart';
import '../features/visits/data/fake_visit_api.dart';
import '../features/visits/data/sqlite_visit_store.dart';
import 'visits_app.dart';

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late Future<VisitsApp> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initialize();
  }

  Future<VisitsApp> _initialize() async {
    final store = await SqliteVisitStore.open();
    final repository = VisitRepository(store);
    await repository.refresh();
    final api = FakeVisitApi();
    return VisitsApp(
      repository: repository,
      api: api,
      sync: SyncService(repository, api),
    );
  }

  void _retry() {
    setState(() => _initialization = _initialize());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VisitsApp>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        if (snapshot.hasError) {
          return MaterialApp(
            home: Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Could not open local storage: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _retry,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return snapshot.requireData;
      },
    );
  }
}
