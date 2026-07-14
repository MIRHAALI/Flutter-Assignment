import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../data/subjects_data.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import 'courses_screen.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AuthController authController;
  final UserModel user;

  const DashboardScreen({
    super.key,
    required this.authController,
    required this.user,
  });

  Future<void> _logout(BuildContext context) async {
    await authController.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(authController: authController),
      ),
      (route) => false,
    );
  }

  void _openSubject(BuildContext context, SubjectModel subject) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(subject: subject),
      ),
    );
  }

  void _openCourses(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CoursesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.indigo,
                  child: Icon(Icons.person, size: 36, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user.email,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              color: Colors.indigo.withOpacity(0.08),
              margin: const EdgeInsets.only(bottom: 20),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.indigo,
                  child: Icon(Icons.cloud_outlined, color: Colors.white),
                ),
                title: const Text('Courses (Live API)'),
                subtitle: const Text(
                  'Fetch, add, edit & delete courses via JSONPlaceholder',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openCourses(context),
              ),
            ),
            const Text(
              'Your Subjects',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...SubjectsData.subjects.map(
              (subject) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: subject.color.withOpacity(0.15),
                    child: Icon(subject.icon, color: subject.color),
                  ),
                  title: Text(subject.name),
                  subtitle: Text(subject.schedule),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openSubject(context, subject),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
