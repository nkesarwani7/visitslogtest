import 'package:material_ui/material_ui.dart';

import '../../domain/visit.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(visit.createdAt.toLocal()));
    final color = visit.isSynced
        ? const Color(0xff176b5b)
        : const Color(0xff805500);
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xffdce3de)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    visit.shopName,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(time, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 6),
            Text(visit.outcome.label),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(visit.note),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  visit.isSynced ? Icons.check_circle_outline : Icons.schedule,
                  size: 17,
                  color: color,
                ),
                const SizedBox(width: 6),
                Text(
                  visit.isSynced ? 'Synced' : 'Pending sync',
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
