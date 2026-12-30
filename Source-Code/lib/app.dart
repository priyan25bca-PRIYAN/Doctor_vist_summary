import 'package:material_ui/material_ui.dart';

import 'models/patient_model.dart';
import 'models/visit_model.dart';
import 'screens/add_visit_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reminder_screen.dart';
import 'screens/visit_details_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class DoctorVisitSummaryApp extends StatefulWidget {
  const DoctorVisitSummaryApp({super.key, this._storage});

  final StorageService? _storage;

  @override
  State<DoctorVisitSummaryApp> createState() => _DoctorVisitSummaryAppState();
}

class _DoctorVisitSummaryAppState extends State<DoctorVisitSummaryApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final StorageService _storage;
  List<VisitModel> _visits = [];
  PatientModel _patient = const PatientModel();
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _storage = widget._storage ?? StorageService();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final visits = await _storage.loadVisits();
      final patient = await _storage.loadPatient();
      if (!mounted) return;
      setState(() {
        _visits = visits;
        _patient = patient;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Unable to load saved data: $error';
        _loading = false;
      });
    }
  }

  Future<bool> _saveVisit(VisitModel visit) async {
    final updatedVisits = [..._visits];
    final index = updatedVisits.indexWhere((item) => item.id == visit.id);
    if (index == -1) {
      updatedVisits.add(visit);
    } else {
      updatedVisits[index] = visit;
    }
    try {
      await _storage.saveVisits(updatedVisits);
      if (!mounted) return false;
      setState(() => _visits = updatedVisits);
      _showMessage(index == -1 ? 'Visit saved.' : 'Visit updated.');
      return true;
    } catch (error) {
      _showMessage('Unable to save visit: $error', isError: true);
      return false;
    }
  }

  Future<VisitModel?> _editVisit(BuildContext context, VisitModel visit) async {
    final updated = await Navigator.of(context).push<VisitModel>(
      MaterialPageRoute(builder: (_) => AddVisitScreen(visit: visit)),
    );
    if (updated == null) return null;
    return await _saveVisit(updated) ? updated : null;
  }

  Future<bool> _deleteVisit(VisitModel visit) async {
    final updatedVisits = _visits.where((item) => item.id != visit.id).toList();
    try {
      await _storage.saveVisits(updatedVisits);
      if (!mounted) return false;
      setState(() => _visits = updatedVisits);
      _showMessage('Visit deleted.');
      return true;
    } catch (error) {
      _showMessage('Unable to delete visit: $error', isError: true);
      return false;
    }
  }

  Future<void> _toggleFollowUp(VisitModel visit) async {
    await _saveVisit(
      visit.copyWith(followUpCompleted: !visit.followUpCompleted),
    );
  }

  Future<void> _savePatient(PatientModel patient) async {
    try {
      await _storage.savePatient(patient);
      if (!mounted) return;
      setState(() => _patient = patient);
      _showMessage('Profile updated.');
    } catch (error) {
      _showMessage('Unable to save profile: $error', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppTheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doctor Visit Summary',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scaffoldMessengerKey: _messengerKey,
      home: _loading
          ? const _LoadingScreen()
          : _loadError != null
          ? _LoadErrorScreen(message: _loadError!, onRetry: _loadData)
          : _AppShell(
              visits: _visits,
              patient: _patient,
              onAdd: (context) async {
                final visit = await Navigator.of(context).push<VisitModel>(
                  MaterialPageRoute(builder: (_) => const AddVisitScreen()),
                );
                if (visit != null) await _saveVisit(visit);
              },
              onSaveVisit: _saveVisit,
              onEdit: _editVisit,
              onDelete: _deleteVisit,
              onToggleFollowUp: _toggleFollowUp,
              onSavePatient: _savePatient,
            ),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({
    required this.visits,
    required this.patient,
    required this.onAdd,
    required this.onSaveVisit,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFollowUp,
    required this.onSavePatient,
  });

  final List<VisitModel> visits;
  final PatientModel patient;
  final ValueChanged<BuildContext> onAdd;
  final Future<bool> Function(VisitModel) onSaveVisit;
  final Future<VisitModel?> Function(BuildContext, VisitModel) onEdit;
  final Future<bool> Function(VisitModel) onDelete;
  final Future<void> Function(VisitModel) onToggleFollowUp;
  final Future<void> Function(PatientModel) onSavePatient;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    (label: 'Dashboard', icon: Icons.dashboard_outlined),
    (label: 'Add Doctor Visit', icon: Icons.add_circle_outline),
    (label: 'Visit History', icon: Icons.history),
    (label: 'Follow-ups', icon: Icons.event_available_outlined),
    (label: 'Patient Profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final wideLayout = MediaQuery.sizeOf(context).width >= 850;
    final title = _destinations[_selectedIndex].label;
    final pages = [
      DashboardScreen(
        visits: widget.visits,
        patient: widget.patient,
        onAdd: () => widget.onAdd(context),
        onVisit: (visit) => _openDetails(context, visit),
        onFollowUps: () => setState(() => _selectedIndex = 3),
      ),
      AddVisitScreen(
        onSave: (visit) async {
          final saved = await widget.onSaveVisit(visit);
          if (saved && mounted) setState(() => _selectedIndex = 0);
          return saved;
        },
      ),
      HistoryScreen(
        visits: widget.visits,
        onVisit: (visit) => _openDetails(context, visit),
      ),
      ReminderScreen(
        visits: widget.visits,
        onVisit: (visit) => _openDetails(context, visit),
        onToggleFollowUp: widget.onToggleFollowUp,
      ),
      ProfileScreen(patient: widget.patient, onSave: widget.onSavePatient),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (wideLayout)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  widget.patient.name.isEmpty
                      ? '?'
                      : widget.patient.name.characters.first.toUpperCase(),
                ),
              ),
            ),
        ],
      ),
      body: Row(
        children: [
          if (wideLayout) _buildSidebar(context),
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: wideLayout
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline),
                  label: 'Add',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.event_available_outlined),
                  label: 'Follow-ups',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 260,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border(right: BorderSide(color: colors.outlineVariant)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Row(
                children: [
                  Icon(Icons.medical_services_outlined, color: colors.primary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Visit Summary',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            for (var index = 0; index < _destinations.length; index++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                child: ListTile(
                  leading: Icon(_destinations[index].icon),
                  title: Text(_destinations[index].label),
                  selected: _selectedIndex == index,
                  selectedColor: colors.primary,
                  selectedTileColor: colors.secondaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onTap: () => setState(() => _selectedIndex = index),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDetails(BuildContext context, VisitModel visit) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VisitDetailsScreen(
          visit: visit,
          onEdit: (current) => widget.onEdit(context, current),
          onDelete: widget.onDelete,
        ),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _LoadErrorScreen extends StatelessWidget {
  const _LoadErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    ),
  );
}
