import 'package:material_ui/material_ui.dart';

import '../models/skillflow_data.dart';
import '../widgets/skillflow_logo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onCourse, required this.onCentre});

  final void Function(SkillCourse course) onCourse;
  final void Function(TrainingCentre centre) onCentre;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final matches = courses
        .where(
          (course) =>
              _query.isEmpty ||
              course.name.toLowerCase().contains(_query) ||
              course.category.toLowerCase().contains(_query),
        )
        .toList();
    const categories = [
      (Icons.laptop, 'Technology'),
      (Icons.palette_outlined, 'Design'),
      (Icons.campaign_outlined, 'Marketing'),
      (Icons.chat_outlined, 'Communication'),
      (Icons.storefront_outlined, 'Business'),
      (Icons.health_and_safety_outlined, 'Health'),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const Row(
            children: [
              SkillFlowLogo(size: 48),
              SizedBox(width: 10),
              Text(
                'SkillFlow',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Welcome back! What will you learn today?'),
          const SizedBox(height: 16),
          TextField(
            key: const Key('course_search'),
            controller: _search,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              hintText: 'Search courses',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          if (_query.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Search results',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            for (final course in matches)
              Card(
                child: ListTile(
                  title: Text(course.name),
                  subtitle: Text('${course.category} • ${course.duration}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onCourse(course),
                ),
              ),
            if (matches.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No matching courses found.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 18),
          Text(
            'Featured courses',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final course in courses.take(3))
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: const Icon(Icons.auto_stories),
                ),
                title: Text(course.name),
                subtitle: Text('₹${course.fees} • ${course.duration}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => widget.onCourse(course),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Skill categories',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1,
            children: [
              for (final category in categories)
                Card(
                  child: InkWell(
                    onTap: () {
                      _search.text = category.$2;
                      setState(() => _query = category.$2.toLowerCase());
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(category.$1, color: colors.primary),
                        const SizedBox(height: 6),
                        Text(
                          category.$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Training centres',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final centre in centres)
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.location_city)),
                title: Text(centre.name),
                subtitle: Text('${centre.location} • ₹${centre.fees}'),
                trailing: Text('${centre.rating} ★'),
                onTap: () => widget.onCentre(centre),
              ),
            ),
        ],
      ),
    );
  }
}
