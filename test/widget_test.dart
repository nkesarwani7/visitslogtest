import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visitslogtest/features/visits/presentation/screens/visits_screen.dart';
import 'package:visitslogtest/features/visits/application/sync_service.dart';
import 'package:visitslogtest/features/visits/data/fake_visit_api.dart';
import 'package:visitslogtest/features/visits/application/visit_repository.dart';

import 'memory_visit_store.dart';

void main() {
  testWidgets('log a visit while offline', (tester) async {
    final repository = VisitRepository(MemoryVisitStore());
    final api = FakeVisitApi()..offline = true;
    final sync = SyncService(repository, api);
    await repository.refresh();
    await tester.pumpWidget(
      MaterialApp(
        home: VisitsScreen(repository: repository, api: api, sync: sync),
      ),
    );
    expect(
      find.text('No visits yet today. Log a visit to get started.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.pump();
    expect(find.text('Enter a shop name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Corner Shop');
    await tester.tap(find.text('Outcome'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interested').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Stock discussion');
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Corner Shop'), findsOneWidget);
    expect(find.text('Pending sync'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
  });
}
