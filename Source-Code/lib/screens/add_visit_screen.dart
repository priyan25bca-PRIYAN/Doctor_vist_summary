import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/visit_model.dart';
import '../widgets/custom_button.dart';

class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({this.visit, this.onSave, super.key});

  final VisitModel? visit;
  final Future<bool> Function(VisitModel visit)? onSave;

  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _patientController;
  late final TextEditingController _doctorController;
  late final TextEditingController _clinicController;
  late final TextEditingController _reasonController;
  late final TextEditingController _diagnosisController;
  late final TextEditingController _instructionsController;
  late final TextEditingController _prescriptionController;
  DateTime? _visitDate;
  DateTime? _followUpDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final visit = widget.visit;
    _patientController = TextEditingController(text: visit?.patientName ?? '');
    _doctorController = TextEditingController(text: visit?.doctorName ?? '');
    _clinicController = TextEditingController(text: visit?.clinicName ?? '');
    _reasonController = TextEditingController(text: visit?.reason ?? '');
    _diagnosisController = TextEditingController(text: visit?.diagnosis ?? '');
    _instructionsController = TextEditingController(
      text: visit?.instructions ?? '',
    );
    _prescriptionController = TextEditingController(
      text: visit?.prescription ?? '',
    );
    _visitDate = visit?.visitDate;
    _followUpDate = visit?.followUpDate;
  }

  @override
  void dispose() {
    _patientController.dispose();
    _doctorController.dispose();
    _clinicController.dispose();
    _reasonController.dispose();
    _diagnosisController.dispose();
    _instructionsController.dispose();
    _prescriptionController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate({required bool isFollowUp}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: (isFollowUp ? _followUpDate : _visitDate) ?? today,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: isFollowUp ? 'Select follow-up date' : 'Select visit date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isFollowUp) {
        _followUpDate = selected;
      } else {
        _visitDate = selected;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_followUpDate != null &&
        _visitDate != null &&
        DateUtils.dateOnly(_followUpDate!)
            .isBefore(DateUtils.dateOnly(_visitDate!))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Follow-up date must be on or after the visit date.'),
        ),
      );
      return;
    }

    final previous = widget.visit;
    final visit = VisitModel(
      id: previous?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      patientName: _patientController.text.trim(),
      doctorName: _doctorController.text.trim(),
      clinicName: _clinicController.text.trim(),
      visitDate: _visitDate!,
      reason: _reasonController.text.trim(),
      diagnosis: _diagnosisController.text.trim(),
      instructions: _instructionsController.text.trim(),
      prescription: _prescriptionController.text.trim(),
      followUpDate: _followUpDate,
      followUpCompleted: previous?.followUpCompleted ?? false,
    );

    if (widget.onSave == null) {
      Navigator.of(context).pop(visit);
      return;
    }

    setState(() => _saving = true);
    final saved = await widget.onSave!(visit);
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved && previous != null) Navigator.of(context).pop(visit);
    if (saved && previous == null) {
      _formKey.currentState!.reset();
      for (final controller in [
        _patientController,
        _doctorController,
        _clinicController,
        _reasonController,
        _diagnosisController,
        _instructionsController,
        _prescriptionController,
      ]) {
        controller.clear();
      }
      setState(() {
        _visitDate = null;
        _followUpDate = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.visit != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit visit details' : 'Add a doctor visit',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Record the details you want to remember from your appointment.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _FormSection(
                  title: 'Visit information',
                  children: [
                    _field(
                      _patientController,
                      'Patient name',
                      validator: _required,
                    ),
                    _field(
                      _doctorController,
                      'Doctor name',
                      validator: _required,
                    ),
                    _field(
                      _clinicController,
                      'Hospital or clinic name',
                      validator: _required,
                    ),
                    _dateField(
                      label: 'Visit date',
                      date: _visitDate,
                      required: true,
                      onTap: () => _chooseDate(isFollowUp: false),
                    ),
                    _field(
                      _reasonController,
                      'Reason for visit',
                      validator: _required,
                      maxLines: 2,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _FormSection(
                  title: 'Visit summary',
                  children: [
                    _field(
                      _diagnosisController,
                      'Diagnosis or doctor-provided notes',
                      validator: _required,
                      maxLines: 3,
                    ),
                    _field(
                      _instructionsController,
                      'Doctor instructions',
                      validator: _required,
                      maxLines: 3,
                    ),
                    _field(
                      _prescriptionController,
                      'Prescription details',
                      validator: _required,
                      maxLines: 3,
                    ),
                    _dateField(
                      label: 'Follow-up date (optional)',
                      date: _followUpDate,
                      required: false,
                      onTap: () => _chooseDate(isFollowUp: true),
                      onClear: _followUpDate == null
                          ? null
                          : () => setState(() => _followUpDate = null),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: CustomButton(
                    label: isEditing ? 'Save changes' : 'Save visit',
                    icon: Icons.save_outlined,
                    isLoading: _saving,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  Widget _field(
    TextEditingController controller,
    String label, {
    required String? Function(String?) validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      maxLines: maxLines,
      validator: validator,
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? date,
    required bool required,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return FormField<DateTime>(
      initialValue: date,
      validator: required && date == null
          ? (_) => 'Please select a date.'
          : null,
      builder: (field) => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: field.errorText,
          suffixIcon: onClear == null
              ? const Icon(Icons.calendar_month_outlined)
              : IconButton(
                  tooltip: 'Clear follow-up date',
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1.2,
            child: Text(
              date == null ? 'Select date' : DateFormat.yMMMMd().format(date),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 580;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (var index = 0; index < children.length; index++)
                      SizedBox(
                        width: wide
                            ? (constraints.maxWidth - 14) / 2
                            : constraints.maxWidth,
                        child: children[index],
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
