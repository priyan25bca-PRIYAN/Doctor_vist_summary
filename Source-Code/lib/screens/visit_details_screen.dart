import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/visit_model.dart';
import '../theme/app_theme.dart';

class VisitDetailsScreen extends StatefulWidget {
  const VisitDetailsScreen({
    required this.visit,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final VisitModel visit;
  final Future<VisitModel?> Function(VisitModel visit) onEdit;
  final Future<bool> Function(VisitModel visit) onDelete;

  @override
  State<VisitDetailsScreen> createState() => _VisitDetailsScreenState();
}

class _VisitDetailsScreenState extends State<VisitDetailsScreen> {
  late VisitModel _visit = widget.visit;

  Future<void> _edit() async {
    final updated = await widget.onEdit(_visit);
    if (updated != null && mounted) setState(() => _visit = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete visit summary?'),
        content: const Text(
          'This visit and its details will be removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await widget.onDelete(_visit);
    if (deleted && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit details'),
        actions: [
          IconButton(
            tooltip: 'Edit visit',
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete visit',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.primary,
                          child: const Icon(Icons.medical_services_outlined),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _visit.doctorName,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(_visit.clinicName),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat.yMMMMd().format(_visit.visitDate),
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _DetailSection(
                  title: 'Patient',
                  icon: Icons.person_outline,
                  value: _visit.patientName,
                ),
                _DetailSection(
                  title: 'Reason for visit',
                  icon: Icons.help_outline,
                  value: _visit.reason,
                ),
                _DetailSection(
                  title: 'Diagnosis or notes',
                  icon: Icons.note_alt_outlined,
                  value: _visit.diagnosis,
                ),
                _DetailSection(
                  title: 'Doctor instructions',
                  icon: Icons.assignment_outlined,
                  value: _visit.instructions,
                ),
                _DetailSection(
                  title: 'Prescription',
                  icon: Icons.medication_outlined,
                  value: _visit.prescription,
                ),
                _DetailSection(
                  title: 'Follow-up',
                  icon: Icons.event_available_outlined,
                  value: _visit.followUpDate == null
                      ? 'No follow-up scheduled'
                      : '${DateFormat.yMMMMd().format(_visit.followUpDate!)} · '
                            '${_visit.followUpCompleted ? 'Completed' : 'Pending'}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    required this.value,
  });

  final String title;
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(value),
        ),
      ),
    );
  }
}
