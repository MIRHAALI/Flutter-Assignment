import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/course_controller.dart';
import '../enums/api_state.dart';
import '../models/course_model.dart';
import 'course_form_screen.dart';

/// Displays the course list, sourced offline-first through
/// [CourseController] -> [CourseRepository]. Provides Add / Edit / Delete
/// actions (with optimistic UI + rollback), pull-to-refresh, and a
/// search/filter field.
///
/// State management: this screen no longer manually calls
/// `addListener`/`setState`. Instead it provides a [CourseController] via
/// `ChangeNotifierProvider` and reads it with `context.watch` /
/// `context.read`, letting `provider` handle rebuilds.
class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CourseController>(
      create: (_) => CourseController()..loadCourses(),
      child: const _CoursesView(),
    );
  }
}

class _CoursesView extends StatelessWidget {
  const _CoursesView();

  Future<void> _openAddForm(BuildContext context) async {
    final controller = context.read<CourseController>();
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(courseController: controller),
      ),
    );
  }

  Future<void> _openEditForm(BuildContext context, CourseModel course) async {
    final controller = context.read<CourseController>();
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(
          courseController: controller,
          existingCourse: course,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, CourseModel course) async {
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
      final controller = context.read<CourseController>();
      // Optimistic delete: the list updates immediately inside the
      // controller; this call awaits the server confirmation/rollback.
      final success = await controller.deleteCourse(course.id!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Course deleted successfully.'
                : (controller.errorMessage ?? 'Delete failed.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CourseController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses (Offline-First)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => context.read<CourseController>().loadCourses(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddForm(context),
        tooltip: 'Add Course',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (controller.isOffline) _OfflineBanner(message: controller.errorMessage),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                onChanged: (value) =>
                    context.read<CourseController>().setSearchQuery(value),
                decoration: InputDecoration(
                  hintText: 'Search courses by title or description',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  isDense: true,
                ),
              ),
            ),
            Expanded(child: _buildBody(context, controller)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CourseController controller) {
    switch (controller.state) {
      case ApiState.idle:
      case ApiState.loading:
        return const Center(child: CircularProgressIndicator());

      case ApiState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  controller.errorMessage ??
                      'Something went wrong while loading courses.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.loadCourses(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case ApiState.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox_outlined,
                    size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                const Text('No courses found yet.'),
                const SizedBox(height: 4),
                const Text(
                  'Tap the + button to add your first course.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        );

      case ApiState.success:
        final courses = controller.filteredCourses;
        if (courses.isEmpty) {
          return const Center(child: Text('No courses match your search.'));
        }
        return RefreshIndicator(
          onRefresh: controller.loadCourses,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              final isSyncing = (course.id ?? 0) < 0;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: isSyncing
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text('${course.id}'),
                  ),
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
                        onPressed: isSyncing
                            ? null
                            : () => _openEditForm(context, course),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                        onPressed: isSyncing
                            ? null
                            : () => _confirmDelete(context, course),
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

/// Small banner shown when the currently displayed course list came from
/// the local offline cache rather than a fresh network response.
class _OfflineBanner extends StatelessWidget {
  final String? message;

  const _OfflineBanner({this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.amber.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18, color: Colors.brown),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message ?? "You're offline. Showing last saved data.",
              style: const TextStyle(fontSize: 12, color: Colors.brown),
            ),
          ),
        ],
      ),
    );
  }
}
