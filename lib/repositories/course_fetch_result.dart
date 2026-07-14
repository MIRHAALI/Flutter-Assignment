import '../models/course_model.dart';

/// Wraps the outcome of [CourseRepository.getCourses] so callers know
/// whether the data came fresh from the API or from the offline cache.
class CourseFetchResult {
  final List<CourseModel> courses;
  final bool isFromCache;

  const CourseFetchResult({
    required this.courses,
    required this.isFromCache,
  });
}
