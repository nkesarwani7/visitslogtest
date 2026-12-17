import 'package:material_ui/material_ui.dart';

import '../features/visits/application/sync_service.dart';
import '../features/visits/application/visit_repository.dart';
import '../features/visits/data/fake_visit_api.dart';
import '../features/visits/presentation/screens/visits_screen.dart';

class VisitsApp extends StatefulWidget {
  const VisitsApp({
    super.key,
    required this.repository,
    required this.api,
    required this.sync,
  });

  final VisitRepository repository;
  final FakeVisitApi api;
  final SyncService sync;

  @override
  State<VisitsApp> createState() => _VisitsAppState();
}

class _VisitsAppState extends State<VisitsApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.sync.start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.sync.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      widget.sync.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.sync.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xff176b5b));
    return MaterialApp(
      title: 'Field Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xfff6f7f4),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: VisitsScreen(
        repository: widget.repository,
        api: widget.api,
        sync: widget.sync,
      ),
    );
  }
}
