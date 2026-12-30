import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/visit_model.dart';
import '../widgets/visit_card.dart';

enum _FollowUpFilter { all, pending, completed }

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({
    required this.visits,
    required this.onVisit,
    required this.onToggleFollowUp,
    super.key,
  });

  final List<VisitModel> visits;
  final ValueChanged<VisitModel> onVisit;
  final Future<void> Function(VisitModel visit) onToggleFollowUp;

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  _FollowUpFilter _filter = _FollowUpFilter.all;

  @override
  Widget build(BuildContext context) {
    final followUps =
        widget.visits.where((visit) => visit.followUpDate != null).where((
          visit,
        ) {
          return switch (_filter) {
            _FollowUpFilter.all => true,
            _FollowUpFilter.pending => !visit.followUpCompleted,
            _FollowUpFilter.completed => visit.followUpCompleted,
          };
        }).toList()..sort((a, b) => a.followUpDate!.compareTo(b.followUpDate!));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Follow-up management',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Keep track of pending and completed follow-ups. '
                'Reminders are shown in this app; no notifications are sent.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              SegmentedButton<_FollowUpFilter>(
                segments: const [
                  ButtonSegment(value: _FollowUpFilter.all, label: Text('All')),
                  ButtonSegment(
                    value: _FollowUpFilter.pending,
                    label: Text('Pending'),
                  ),
                  ButtonSegment(
                    value: _FollowUpFilter.completed,
                    label: Text('Completed'),
                  ),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) =>
                    setState(() => _filter = selection.first),
              ),
              const SizedBox(height: 18),
              if (followUps.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Text(
                        widget.visits.any((visit) => visit.followUpDate != null)
                            ? 'No follow-ups match this filter.'
                            : 'No follow-up dates have been added yet.',
                      ),
                    ),
                  ),
                )
              else
                for (final visit in followUps)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                      child: Column(
                        children: [
                          VisitCard(
                            visit: visit,
                            onTap: () => widget.onVisit(visit),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${visit.followUpCompleted ? 'Completed' : 'Due'} '
                                  '${DateFormat.yMMMd().format(visit.followUpDate!)}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => widget.onToggleFollowUp(visit),
                                icon: Icon(
                                  visit.followUpCompleted
                                      ? Icons.undo
                                      : Icons.check_circle_outline,
                                ),
                                label: Text(
                                  visit.followUpCompleted
                                      ? 'Mark pending'
                                      : 'Mark completed',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
