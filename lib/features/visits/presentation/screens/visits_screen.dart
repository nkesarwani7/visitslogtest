import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../application/sync_service.dart';
import '../../application/visit_repository.dart';
import '../../data/fake_visit_api.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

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

class _VisitsScreenState extends State<VisitsScreen> {
  Future<void> _openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LogVisitScreen(repository: widget.repository, sync: widget.sync),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.repository,
          builder: (context, _) {
            final visits = widget.repository.today;
            final pending = visits.where((v) => !v.isSynced).length;
            final now = DateTime.now();
            final date = MaterialLocalizations.of(context).formatFullDate(now);
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        'FIELD LOG',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Today’s visits",
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(date, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xffe1eee8),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cloud_done_outlined,
                              color: Color(0xff176b5b),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${visits.length} visits · ${visits.length - pending} synced · $pending pending',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Simulate offline'),
                        subtitle: const Text(
                          'Test saving and retrying without signal',
                        ),
                        value: widget.api.offline,
                        onChanged: (value) {
                          setState(() => widget.api.offline = value);
                          if (!value) unawaited(widget.sync.sync(force: true));
                        },
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Text(
                            'Visit history',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () =>
                                unawaited(widget.sync.sync(force: true)),
                            icon: const Icon(Icons.sync),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (visits.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'No visits yet today. Log a visit to get started.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    sliver: SliverList.builder(
                      itemCount: visits.length,
                      itemBuilder: (context, index) =>
                          VisitCard(visit: visits[index]),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Log visit'),
      ),
    );
  }
}
