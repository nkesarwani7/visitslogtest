import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../application/sync_service.dart';
import '../../application/visit_repository.dart';
import '../../domain/visit_outcome.dart';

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

class _LogVisitScreenState extends State<LogVisitScreen> {
  final _form = GlobalKey<FormState>();
  final _shop = TextEditingController();
  final _note = TextEditingController();
  VisitOutcome? _outcome;
  bool _saving = false;

  @override
  void dispose() {
    _shop.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate() || _outcome == null) return;
    setState(() => _saving = true);
    try {
      await widget.repository.logVisit(_shop.text, _outcome!, _note.text);
      unawaited(widget.sync.sync());
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save visit. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log a visit')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Visit details',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text('Saved on this device, even without a connection.'),
              const SizedBox(height: 24),
              TextFormField(
                controller: _shop,
                decoration: const InputDecoration(labelText: 'Shop name'),
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a shop name'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<VisitOutcome>(
                initialValue: _outcome,
                decoration: const InputDecoration(labelText: 'Outcome'),
                items: VisitOutcome.values
                    .map(
                      (outcome) => DropdownMenuItem(
                        value: outcome,
                        child: Text(outcome.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _outcome = value),
                validator: (value) =>
                    value == null ? 'Choose an outcome' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_saving ? 'Saving…' : 'Save visit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
