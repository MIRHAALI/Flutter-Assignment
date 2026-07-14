import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course_model.dart';

/// Thin, isolated API layer for course CRUD operations.
///
/// This is the ONLY class in the app that knows about HTTP or the
/// JSONPlaceholder endpoints. Controllers/screens never call `http`
/// directly - they call these methods and work with [CourseModel] objects.
///
/// API used: JSONPlaceholder (https://jsonplaceholder.typicode.com)
/// Docs followed: https://jsonplaceholder.typicode.com/guide
///
/// Note: JSONPlaceholder is a fake REST API. POST/PUT/PATCH/DELETE calls
/// return realistic success responses (e.g. POST returns a fake new id,
/// such as 101) but nothing is actually persisted server-side. This is
/// expected/documented behavior of the API, which is why the controller
/// layer keeps its own in-memory list and updates it optimistically after
/// each successful response, so the UI still behaves like a real CRUD app.
class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  /// GET /posts?_limit=10 - fetch a course list.
  Future<List<CourseModel>> fetchCourses() async {
    final uri = Uri.parse('$_baseUrl/posts?_limit=10');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to fetch courses (status ${response.statusCode})');
  }

  /// POST /posts - create a new course.
  Future<CourseModel> addCourse(CourseModel course) async {
    final uri = Uri.parse('$_baseUrl/posts');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return CourseModel.fromJson(json);
    }
    throw Exception('Failed to add course (status ${response.statusCode})');
  }

  /// PUT /posts/{id} - update an existing course.
  Future<CourseModel> updateCourse(CourseModel course) async {
    if (course.id == null) {
      throw Exception('Cannot update a course without an id');
    }
    final uri = Uri.parse('$_baseUrl/posts/${course.id}');
    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      // JSONPlaceholder echoes back the id correctly for PUT, but fall back
      // to the original course id just in case.
      return CourseModel.fromJson(json).copyWith(id: course.id);
    }
    throw Exception('Failed to update course (status ${response.statusCode})');
  }

  /// DELETE /posts/{id} - delete a course.
  Future<void> deleteCourse(int id) async {
    final uri = Uri.parse('$_baseUrl/posts/$id');
    final response = await http.delete(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete course (status ${response.statusCode})');
    }
  }
}
