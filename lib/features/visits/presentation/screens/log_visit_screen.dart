import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../application/sync_service.dart';
import '../../application/visit_repository.dart';
import '../../domain/visit_outcome.dart';

part 'log_visit_screen_state.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({
    super.key,
    required this.repository,
    required this.sync,
  });
  final VisitRepository repository;
  final SyncService sync;

  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}
