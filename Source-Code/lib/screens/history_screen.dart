import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/visit_model.dart';
import '../widgets/visit_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({required this.visits, required this.onVisit, super.key});

  final List<VisitModel> visits;
  final ValueChanged<VisitModel> onVisit;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  DateTime? _filterDate;
  bool _newestFirst = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'Filter visits by date',
    );
    if (selected != null) setState(() => _filterDate = selected);
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered =
        widget.visits.where((visit) {
          final matchesDoctor = visit.doctorName.toLowerCase().contains(query);
          final matchesDate =
              _filterDate == null ||
              DateUtils.isSameDay(visit.visitDate, _filterDate);
          return matchesDoctor && matchesDate;
        }).toList()..sort(
          (a, b) => _newestFirst
              ? b.visitDate.compareTo(a.visitDate)
              : a.visitDate.compareTo(b.visitDate),
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your medical history',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text('${widget.visits.length} saved visit(s)'),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 320,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search doctor name',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _chooseDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      _filterDate == null
                          ? 'Filter by date'
                          : DateFormat.yMMMd().format(_filterDate!),
                    ),
                  ),
                  if (_filterDate != null)
                    TextButton(
                      onPressed: () => setState(() => _filterDate = null),
                      child: const Text('Clear date'),
                    ),
                  DropdownButton<bool>(
                    value: _newestFirst,
                    items: const [
                      DropdownMenuItem(
                        value: true,
                        child: Text('Newest first'),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text('Oldest first'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _newestFirst = value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Text(
                        widget.visits.isEmpty
                            ? 'No visits have been saved yet.'
                            : 'No visits match these filters.',
                      ),
                    ),
                  ),
                )
              else
                for (final visit in filtered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: VisitCard(
                      visit: visit,
                      onTap: () => widget.onVisit(visit),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
