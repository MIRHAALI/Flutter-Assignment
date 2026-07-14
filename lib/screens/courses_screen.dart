import 'package:flutter/material.dart';
import '../controllers/course_controller.dart';
import '../enums/api_state.dart';
import '../models/course_model.dart';
import 'course_form_screen.dart';

/// Displays the live course list fetched from JSONPlaceholder and exposes
/// Add / Edit / Delete actions. Handles loading, success, and error states
/// explicitly via [ApiState].
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  late final CourseController _courseController;

  @override
  void initState() {
    super.initState();
    _courseController = CourseController();
    _courseController.addListener(_onControllerChanged);
    _courseController.loadCourses();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _courseController.removeListener(_onControllerChanged);
    _courseController.dispose();
    super.dispose();
  }

  Future<void> _openAddForm() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(courseController: _courseController),
      ),
    );
    if (result == true && mounted) setState(() {});
  }

  Future<void> _openEditForm(CourseModel course) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(
          courseController: _courseController,
          existingCourse: course,
        ),
      ),
    );
    if (result == true && mounted) setState(() {});
  }

  Future<void> _confirmDelete(CourseModel course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Course'),
        content: Text(
          'Are you sure you want to delete "${course.title}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && course.id != null) {
      final success = await _courseController.deleteCourse(course.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Course deleted successfully.'
                : (_courseController.errorMessage ?? 'Delete failed.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses (Live API)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => _courseController.loadCourses(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddForm,
        tooltip: 'Add Course',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    switch (_courseController.state) {
      case ApiState.loading:
        return const Center(child: CircularProgressIndicator());

      case ApiState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  _courseController.errorMessage ??
                      'Something went wrong while loading courses.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _courseController.loadCourses(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case ApiState.success:
      case ApiState.idle:
        final courses = _courseController.courses;
        if (courses.isEmpty) {
          return const Center(child: Text('No courses found.'));
        }
        return RefreshIndicator(
          onRefresh: _courseController.loadCourses,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${course.id ?? '-'}')),
                  title: Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    course.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit',
                        onPressed: () => _openEditForm(course),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                        onPressed: () => _confirmDelete(course),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
    }
  }
}
