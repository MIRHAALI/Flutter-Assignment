import 'package:flutter/foundation.dart';
import '../enums/api_state.dart';
import '../models/course_model.dart';
import '../repositories/course_repository.dart';

/// State-management layer for courses (used with `provider`'s
/// `ChangeNotifierProvider`). This is the ONLY layer the UI talks to for
/// course data - it never calls the API service or local storage
/// directly, always going through [CourseRepository]:
///
///   UI -> CourseController (state mgmt) -> CourseRepository -> CourseService / CourseLocalDataSource
///
/// Responsibilities:
/// - Tracks [ApiState] (idle / loading / success / empty / error) so the
///   UI can render each case declaratively.
/// - Applies optimistic UI updates for add/update/delete, rolling back if
///   the underlying API call fails.
/// - Tracks whether the currently displayed data came from the offline
///   cache (`isOffline`) so the UI can surface that to the user.
/// - Owns the search/filter query so filtering logic lives in the state
///   layer, not in a widget's build method.
class CourseController extends ChangeNotifier {
  final CourseRepository _repository;

  CourseController({CourseRepository? repository})
      : _repository = repository ?? CourseRepository();

  ApiState _state = ApiState.idle;
  List<CourseModel> _courses = [];
  String? _errorMessage;
  bool _isOffline = false;
  String _searchQuery = '';

  ApiState get state => _state;
  List<CourseModel> get courses => List.unmodifiable(_courses);
  String? get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;
  String get searchQuery => _searchQuery;

  /// Courses filtered by the current search query (title or description).
  /// Kept as a derived getter so there is a single source of truth for
  /// "what the list currently contains".
  List<CourseModel> get filteredCourses {
    if (_searchQuery.trim().isEmpty) return courses;
    final q = _searchQuery.trim().toLowerCase();
    return _courses
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q))
        .toList();
  }

  /// Updates the search query and re-notifies listeners so the filtered
  /// list re-renders. Business logic (the actual filtering) stays in
  /// [filteredCourses] rather than in the widget tree.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// READ - loads courses via the repository (API-first, offline-cache
  /// fallback) and updates state accordingly.
  Future<void> loadCourses() async {
    _state = ApiState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getCourses();
      _courses = result.courses;
      _isOffline = result.isFromCache;
      _state = _courses.isEmpty ? ApiState.empty : ApiState.success;
      if (_isOffline) {
        _errorMessage = 'You appear to be offline. Showing last saved data.';
      }
    } catch (_) {
      _state = ApiState.error;
      _errorMessage =
          'Could not load courses. Check your connection and try again.';
    }
    notifyListeners();
  }

  /// CREATE - optimistically inserts a temporary course immediately, then
  /// confirms/replaces it with the server response. Rolls back (removes
  /// the temporary entry) if the request fails.
  Future<bool> addCourse({
    required String title,
    required String description,
  }) async {
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final optimisticCourse = CourseModel(
      id: tempId,
      title: title,
      description: description,
    );

    _courses = [optimisticCourse, ..._courses];
    _state = ApiState.success;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.addCourse(
        CourseModel(title: title, description: description),
      );
      final confirmedId = created.id ?? tempId;
      _courses = _courses
          .map((c) => c.id == tempId ? created.copyWith(id: confirmedId) : c)
          .toList();
      await _repository.syncCacheWith(_courses);
      notifyListeners();
      return true;
    } catch (_) {
      // Rollback: remove the optimistic entry.
      _courses = _courses.where((c) => c.id != tempId).toList();
      _errorMessage = 'Could not add course. Please try again.';
      if (_courses.isEmpty) _state = ApiState.empty;
      notifyListeners();
      return false;
    }
  }

  /// UPDATE - optimistically applies the edit immediately, then confirms
  /// with the server. Rolls back to the previous version on failure.
  Future<bool> updateCourse(CourseModel updatedCourse) async {
    final index = _courses.indexWhere((c) => c.id == updatedCourse.id);
    if (index == -1) return false;

    final previous = _courses[index];
    _courses = List.of(_courses)..[index] = updatedCourse;
    _errorMessage = null;
    notifyListeners();

    try {
      final confirmed = await _repository.updateCourse(updatedCourse);
      final idx = _courses.indexWhere((c) => c.id == updatedCourse.id);
      if (idx != -1) {
        _courses = List.of(_courses)..[idx] = confirmed;
      }
      await _repository.syncCacheWith(_courses);
      notifyListeners();
      return true;
    } catch (_) {
      // Rollback to the previous version.
      final idx = _courses.indexWhere((c) => c.id == updatedCourse.id);
      if (idx != -1) {
        _courses = List.of(_courses)..[idx] = previous;
      }
      _errorMessage = 'Could not update course. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// DELETE - optimistically removes the course immediately, then confirms
  /// with the server. Re-inserts the course at its original position if
  /// the request fails.
  Future<bool> deleteCourse(int id) async {
    final index = _courses.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    final removed = _courses[index];
    _courses = List.of(_courses)..removeAt(index);
    if (_courses.isEmpty) _state = ApiState.empty;
    notifyListeners();

    try {
      await _repository.deleteCourse(id);
      await _repository.syncCacheWith(_courses);
      notifyListeners();
      return true;
    } catch (_) {
      // Rollback: reinsert at the original position.
      _courses = List.of(_courses)..insert(index, removed);
      _state = ApiState.success;
      _errorMessage = 'Could not delete course. Please try again.';
      notifyListeners();
      return false;
    }
  }
}
