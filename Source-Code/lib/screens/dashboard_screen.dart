import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/patient_model.dart';
import '../models/visit_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/visit_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.visits,
    required this.patient,
    required this.onAdd,
    required this.onVisit,
    required this.onFollowUps,
    super.key,
  });

  final List<VisitModel> visits;
  final PatientModel patient;
  final VoidCallback onAdd;
  final ValueChanged<VisitModel> onVisit;
  final VoidCallback onFollowUps;

  @override
  Widget build(BuildContext context) {
    final sortedVisits = [...visits]
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
    final upcomingFollowUps =
        visits
            .where(
              (visit) =>
                  visit.followUpDate != null &&
                  !visit.followUpCompleted &&
                  !DateUtils.dateOnly(visit.followUpDate!)
                      .isBefore(DateUtils.dateOnly(DateTime.now())),
            )
            .toList()
          ..sort((a, b) => a.followUpDate!.compareTo(b.followUpDate!));

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 900
            ? 3
            : constraints.maxWidth > 560
            ? 2
            : 1;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name.isEmpty
                        ? 'Welcome'
                        : 'Welcome, ${patient.name}',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your doctor visits and care details, in one place.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      CustomButton(
                        label: 'Add doctor visit',
                        icon: Icons.add,
                        onPressed: onAdd,
                      ),
                      OutlinedButton.icon(
                        onPressed: onFollowUps,
                        icon: const Icon(Icons.event_available_outlined),
                        label: const Text('View follow-ups'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: columns == 1 ? 3.2 : 2.1,
                    children: [
                      DashboardCard(
                        title: 'Total doctor visits',
                        value: '${visits.length}',
                        icon: Icons.medical_services_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      DashboardCard(
                        title: 'Upcoming follow-ups',
                        value: '${upcomingFollowUps.length}',
                        icon: Icons.event_available_outlined,
                        color: const Color(0xFF16866A),
                      ),
                      DashboardCard(
                        title: 'Latest visit',
                        value: sortedVisits.isEmpty
                            ? '—'
                            : DateFormat.MMMd().format(
                                sortedVisits.first.visitDate,
                              ),
                        icon: Icons.history,
                        color: const Color(0xFF7257B5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recent visits',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (visits.isNotEmpty)
                        TextButton(
                          onPressed: onFollowUps,
                          child: const Text('Upcoming follow-ups'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (sortedVisits.isEmpty)
                    _EmptyDashboard(onAdd: onAdd)
                  else
                    for (final visit in sortedVisits.take(5))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: VisitCard(
                          visit: visit,
                          onTap: () => onVisit(visit),
                        ),
                      ),
                  if (upcomingFollowUps.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Next follow-up',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.notifications_active_outlined,
                        ),
                        title: Text(upcomingFollowUps.first.doctorName),
                        subtitle: Text(
                          '${upcomingFollowUps.first.clinicName} · '
                          '${DateFormat.yMMMd().format(upcomingFollowUps.first.followUpDate!)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => onVisit(upcomingFollowUps.first),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.folder_open_outlined,
                size: 42,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'No visit summaries yet',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              const Text('Add your first doctor visit to get started.'),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Create a visit summary'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
