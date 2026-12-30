import 'package:material_ui/material_ui.dart';

import '../models/skillflow_data.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.favouriteIds,
    required this.onCourse,
  });

  final Set<String> favouriteIds;
  final void Function(SkillCourse course) onCourse;

  @override
  Widget build(BuildContext context) {
    final saved = courses
        .where((course) => favouriteIds.contains(course.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved courses')),
      body: saved.isEmpty
          ? const Center(
              child: Text('No saved courses yet.', textAlign: TextAlign.center),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final course in saved)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.favorite)),
                      title: Text(course.name),
                      subtitle: Text('${course.category} • ₹${course.fees}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => onCourse(course),
                    ),
                  ),
              ],
            ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.onEdit,
    required this.onLogout,
  });

  final String name;
  final String email;
  final String phone;
  final void Function(String name, String email, String phone) onEdit;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(radius: 44, child: Icon(Icons.person, size: 44)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(email),
                ),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone'),
                  subtitle: Text(phone),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('edit_profile_button'),
            onPressed: () => _showEditDialog(context),
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('logout_button'),
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final nameController = TextEditingController(text: name);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('edit_name'),
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                key: const Key('edit_email'),
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                key: const Key('edit_phone'),
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty ||
                  emailController.text.trim().isEmpty ||
                  phoneController.text.trim().isEmpty) {
                return;
              }
              onEdit(
                nameController.text.trim(),
                emailController.text.trim(),
                phoneController.text.trim(),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
