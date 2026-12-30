import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/skillflow_data.dart';

class CentreListScreen extends StatelessWidget {
  const CentreListScreen({super.key, required this.onCentre});

  final void Function(TrainingCentre centre) onCentre;

  Future<void> _launch(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Training centres')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: centres.length,
        itemBuilder: (context, index) {
          final centre = centres[index];
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onCentre(centre),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.location_city),
                      ),
                      title: Text(centre.name),
                      subtitle: Text('${centre.location} • ₹${centre.fees}'),
                      trailing: Text('${centre.rating} ★'),
                    ),
                    const SizedBox(width: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => _launch(
                          Uri.parse(
                            'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(centre.address)}',
                          ),
                        ),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('View Location'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CentreDetailsScreen extends StatefulWidget {
  const CentreDetailsScreen({super.key, required this.centre});

  final TrainingCentre centre;

  @override
  State<CentreDetailsScreen> createState() => _CentreDetailsScreenState();
}

class _CentreDetailsScreenState extends State<CentreDetailsScreen> {
  final _reviewName = TextEditingController();
  final _reviewComment = TextEditingController();
  int _selectedRating = 5;
  final Map<String, List<CentreReview>> _reviews = {
    'pune-skill': const [
      CentreReview(
        name: 'Aarav',
        comment: 'Excellent trainers and practical lessons.',
        rating: 5,
      ),
    ],
  };

  @override
  void dispose() {
    _reviewName.dispose();
    _reviewComment.dispose();
    super.dispose();
  }

  Future<void> _launch(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final centre = widget.centre;
    final reviews = _reviews[centre.id] ?? const <CentreReview>[];
    return Scaffold(
      appBar: AppBar(title: Text(centre.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    centre.name,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${centre.location} • ₹${centre.fees} • ${centre.rating} ★',
                  ),
                  const SizedBox(height: 6),
                  Text(centre.address),
                  const SizedBox(height: 6),
                  Text(centre.phone),
                  Text(centre.email),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            _launch(Uri(scheme: 'tel', path: centre.phone)),
                        icon: const Icon(Icons.call),
                        label: const Text('Call'),
                      ),
                      FilledButton.icon(
                        onPressed: () =>
                            _launch(Uri(scheme: 'mailto', path: centre.email)),
                        icon: const Icon(Icons.email),
                        label: const Text('Email'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _launch(
                          Uri.parse(
                            'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(centre.address)}',
                          ),
                        ),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('View Location'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Student reviews',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (reviews.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No reviews yet.'),
              ),
            )
          else
            for (final review in reviews)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(review.name),
                  subtitle: Text(review.comment),
                  trailing: Text('${review.rating} ★'),
                ),
              ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Write a review',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('review_name'),
                    controller: _reviewName,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedRating,
                    decoration: const InputDecoration(
                      labelText: 'Rating',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(
                      5,
                      (index) => DropdownMenuItem(
                        value: index + 1,
                        child: Text('${index + 1} ★'),
                      ),
                    ),
                    onChanged: (value) =>
                        setState(() => _selectedRating = value ?? 5),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('review_comment'),
                    controller: _reviewComment,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Comment',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('submit_review'),
                    onPressed: () {
                      if (_reviewName.text.trim().isEmpty ||
                          _reviewComment.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Enter your name and review'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _reviews.putIfAbsent(centre.id, () => []);
                        _reviews[centre.id]!.add(
                          CentreReview(
                            name: _reviewName.text.trim(),
                            comment: _reviewComment.text.trim(),
                            rating: _selectedRating,
                          ),
                        );
                        _reviewName.clear();
                        _reviewComment.clear();
                      });
                    },
                    child: const Text('Submit review'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
