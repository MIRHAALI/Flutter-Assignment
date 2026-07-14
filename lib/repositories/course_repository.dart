import '../data/local/course_local_data_source.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';
import 'course_fetch_result.dart';

/// Repository layer implementing the required data flow:
///   UI -> State Management -> Repository -> API Service -> Local Database
///
/// [CourseRepository] is the single source of truth the [CourseController]
/// talks to. It decides whether to serve data from the network or fall
/// back to the local (Hive) cache, and keeps the cache synchronized after
/// every successful network operation. Neither [CourseService] (HTTP-only)
/// nor [CourseLocalDataSource] (storage-only) know about each other or
/// about this offline-first decision logic - that responsibility lives
/// here, and here alone.
class CourseRepository {
  final CourseService _apiService;
  final CourseLocalDataSource _localDataSource;

  CourseRepository({
    CourseService? apiService,
    CourseLocalDataSource? localDataSource,
  })  : _apiService = apiService ?? CourseService(),
        _localDataSource = localDataSource ?? CourseLocalDataSource();

  /// READ - tries the API first. On success, caches the result locally and
  /// returns it. If the network call fails (e.g. device is offline), falls
  /// back to whatever was last cached locally so the app still has
  /// something to show. Only rethrows if there is also no local cache.
  Future<CourseFetchResult> getCourses() async {
    try {
      final remote = await _apiService.fetchCourses();
      await _localDataSource.cacheCourses(remote);
      return CourseFetchResult(courses: remote, isFromCache: false);
    } catch (_) {
      final cached = await _localDataSource.getCachedCourses();
      if (cached.isNotEmpty) {
        return CourseFetchResult(courses: cached, isFromCache: true);
      }
      rethrow;
    }
  }

  /// CREATE - delegates to the API service. Throws on failure so the
  /// controller can roll back its optimistic UI update.
  Future<CourseModel> addCourse(CourseModel course) {
    return _apiService.addCourse(course);
  }

  /// UPDATE - delegates to the API service.
  Future<CourseModel> updateCourse(CourseModel course) {
    return _apiService.updateCourse(course);
  }

  /// DELETE - delegates to the API service.
  Future<void> deleteCourse(int id) {
    return _apiService.deleteCourse(id);
  }

  /// Re-writes the local cache to match the controller's current in-memory
  /// list. Called by the controller after successful create/update/delete
  /// operations so the offline cache is kept in sync whenever a network
  /// operation succeeds.
  Future<void> syncCacheWith(List<CourseModel> courses) {
    return _localDataSource.cacheCourses(courses);
  }
}
