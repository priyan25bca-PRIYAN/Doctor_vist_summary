import 'package:material_ui/material_ui.dart';

import '../models/skillflow_data.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.onCourse,
    this.onCompare,
    this.onCentres,
  });

  final void Function(SkillCourse course) onCourse;
  final VoidCallback? onCompare;
  final VoidCallback? onCentres;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _category = 'All';
  String _location = 'All';
  int _budget = 25000;

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      ...{for (final course in courses) course.category},
    ];
    final locations = [
      'All',
      ...{for (final course in courses) course.location},
    ];
    final results = courses.where((course) {
      return (_category == 'All' || course.category == _category) &&
          (_location == 'All' || course.location == _location) &&
          course.fees <= _budget;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore courses'),
        actions: [
          if (widget.onCentres != null)
            IconButton(
              tooltip: 'Training centres',
              onPressed: widget.onCentres,
              icon: const Icon(Icons.location_city),
            ),
          if (widget.onCompare != null)
            IconButton(
              tooltip: 'Compare courses',
              onPressed: widget.onCompare,
              icon: const Icon(Icons.compare_arrows),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
            items: categories
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) => setState(() => _category = value ?? 'All'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _location,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                  items: locations
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _location = value ?? 'All'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _budget,
                  decoration: const InputDecoration(
                    labelText: 'Budget',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 10000, child: Text('Up to ₹10k')),
                    DropdownMenuItem(value: 15000, child: Text('Up to ₹15k')),
                    DropdownMenuItem(value: 20000, child: Text('Up to ₹20k')),
                    DropdownMenuItem(value: 25000, child: Text('Up to ₹25k')),
                  ],
                  onChanged: (value) =>
                      setState(() => _budget = value ?? 25000),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No courses match these filters.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          for (final course in results)
            Card(
              child: ListTile(
                key: Key('course_${course.id}'),
                leading: const CircleAvatar(child: Icon(Icons.school)),
                title: Text(course.name),
                subtitle: Text(
                  '${course.category} • ${course.duration} • ₹${course.fees}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => widget.onCourse(course),
              ),
            ),
        ],
      ),
    );
  }
}

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({
    super.key,
    required this.course,
    this.isFavourite = false,
    this.onFavourite,
  });

  final SkillCourse course;
  final bool isFavourite;
  final VoidCallback? onFavourite;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: Key('course_details_${course.id}'),
      appBar: AppBar(
        title: Text(course.name),
        actions: [
          if (onFavourite != null)
            IconButton(
              key: const Key('favourite_button'),
              tooltip: isFavourite ? 'Remove from saved' : 'Save course',
              onPressed: onFavourite,
              icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            course.name,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(course.description),
          const SizedBox(height: 20),
          _DetailRow(
            icon: Icons.currency_rupee,
            label: 'Fees',
            value: '₹${course.fees}',
          ),
          _DetailRow(
            icon: Icons.schedule,
            label: 'Duration',
            value: course.duration,
          ),
          _DetailRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: course.location,
          ),
          _DetailRow(
            icon: Icons.grade_outlined,
            label: 'Rating',
            value: '${course.rating} / 5',
          ),
          _DetailRow(
            icon: Icons.person_outline,
            label: 'Eligibility',
            value: course.eligibility,
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('enroll_button'),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Enrolled in ${course.name}')),
              );
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            child: const Text('Enroll Now'),
          ),
        ],
      ),
    );
  }
}

class CourseComparisonScreen extends StatefulWidget {
  const CourseComparisonScreen({super.key});

  @override
  State<CourseComparisonScreen> createState() => _CourseComparisonScreenState();
}

class _CourseComparisonScreenState extends State<CourseComparisonScreen> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final selectedCourses = courses
        .where((course) => _selected.contains(course.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Compare courses')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final course in courses)
            CheckboxListTile(
              value: _selected.contains(course.id),
              title: Text(course.name),
              subtitle: Text(
                '₹${course.fees} • ${course.duration} • ${course.rating} stars',
              ),
              onChanged: (value) {
                setState(() {
                  if (value ?? false) {
                    _selected.add(course.id);
                  } else {
                    _selected.remove(course.id);
                  }
                });
              },
            ),
          const Divider(),
          if (selectedCourses.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select courses to compare.',
                textAlign: TextAlign.center,
              ),
            )
          else
            for (final course in selectedCourses)
              Card(
                child: ListTile(
                  title: Text(course.name),
                  subtitle: Text(
                    'Fees: ₹${course.fees}\nDuration: ${course.duration}\nRating: ${course.rating}',
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
