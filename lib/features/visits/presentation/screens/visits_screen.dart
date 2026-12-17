import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../application/sync_service.dart';
import '../../application/visit_repository.dart';
import '../../data/fake_visit_api.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

part 'visits_screen_state.dart';

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({
    super.key,
    required this.repository,
    required this.api,
    required this.sync,
  });

  final VisitRepository repository;
  final FakeVisitApi api;
  final SyncService sync;

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}
