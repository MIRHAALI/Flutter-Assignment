import 'package:flutter/foundation.dart';
import '../enums/api_state.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';

/// Controller layer that owns all course CRUD business logic and state
/// handling (loading / success / error), keeping API and state-management
/// details out of the widget tree entirely.
class CourseController extends ChangeNotifier {
  final CourseService _courseService;

  CourseController({CourseService? courseService})
      : _courseService = courseService ?? CourseService();

  ApiState _state = ApiState.idle;
  List<CourseModel> _courses = [];
  String? _errorMessage;

  ApiState get state => _state;
  List<CourseModel> get courses => List.unmodifiable(_courses);
  String? get errorMessage => _errorMessage;

  /// READ - fetches the course list from the API.
  Future<void> loadCourses() async {
    _state = ApiState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _courses = await _courseService.fetchCourses();
      _state = ApiState.success;
    } catch (e) {
      _state = ApiState.error;
      _errorMessage = 'Could not load courses. Please try again.';
    }
    notifyListeners();
  }

  /// CREATE - adds a new course via the API, then updates the local list
  /// so the UI reflects the change immediately.
  Future<bool> addCourse({
    required String title,
    required String description,
  }) async {
    try {
      final created = await _courseService.addCourse(
        CourseModel(title: title, description: description),
      );
      // JSONPlaceholder doesn't truly persist the new record, so ensure it
      // has a usable unique id locally for subsequent edit/delete actions.
      final safeId = created.id ??
          (_courses.isEmpty
              ? 1
              : _courses.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) +
                  1);
      _courses = [..._courses, created.copyWith(id: safeId)];
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not add course. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// UPDATE - edits an existing course via the API, then reflects the
  /// change in the local list.
  Future<bool> updateCourse(CourseModel course) async {
    try {
      final updated = await _courseService.updateCourse(course);
      _courses = _courses
          .map((c) => c.id == course.id ? updated : c)
          .toList(growable: false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not update course. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// DELETE - removes a course via the API, then removes it from the local
  /// list on success.
  Future<bool> deleteCourse(int id) async {
    try {
      await _courseService.deleteCourse(id);
      _courses = _courses.where((c) => c.id != id).toList(growable: false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not delete course. Please try again.';
      notifyListeners();
      return false;
    }
  }
}
