import 'package:hive_flutter/hive_flutter.dart';
import '../../models/course_model.dart';

/// Local persistence layer for courses, backed by Hive.
///
/// This class ONLY knows how to read/write the local cache — it has no
/// knowledge of HTTP, JSONPlaceholder, or app-level business rules. It is
/// used exclusively by [CourseRepository], never directly by controllers
/// or UI, keeping the data flow strictly:
///   UI -> State Management -> Repository -> API Service / Local DB
///
/// Courses are stored as plain `List<Map>` under a single box key, which
/// Hive supports natively for primitive/JSON-like types without requiring
/// generated TypeAdapters.
class CourseLocalDataSource {
  static const String _boxName = 'courses_box';
  static const String _coursesKey = 'cached_courses';

  Future<Box> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box(_boxName);
    }
    return Hive.openBox(_boxName);
  }

  /// Persists the given courses to local storage, overwriting any
  /// previously cached data. Called after every successful API operation
  /// so the cache stays synchronized whenever the internet is available.
  Future<void> cacheCourses(List<CourseModel> courses) async {
    final box = await _openBox();
    final serialized = courses.map((c) => c.toJson()).toList();
    await box.put(_coursesKey, serialized);
  }

  /// Returns the last cached course list, or an empty list if nothing has
  /// been cached yet (e.g. first ever launch with no connectivity).
  Future<List<CourseModel>> getCachedCourses() async {
    final box = await _openBox();
    final raw = box.get(_coursesKey);
    if (raw == null) return [];

    final list = raw as List;
    return list
        .map((e) => CourseModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Clears the local cache entirely (not currently used by the UI, but
  /// exposed for completeness / testing).
  Future<void> clearCache() async {
    final box = await _openBox();
    await box.delete(_coursesKey);
  }
}
