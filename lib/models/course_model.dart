/// Represents a "course" for the CRUD extension.
///
/// JSONPlaceholder does not have a real `/courses` resource, so — as is
/// standard practice when practicing against it — we model courses on top
/// of its `/posts` resource:
///   course.id          <-> post.id
///   course.title       <-> post.title
///   course.description <-> post.body
///   course.userId      <-> post.userId
///
/// See: https://jsonplaceholder.typicode.com/guide (Resources section).
class CourseModel {
  final int? id;
  final String title;
  final String description;
  final int userId;

  const CourseModel({
    this.id,
    required this.title,
    required this.description,
    this.userId = 1,
  });

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        'body': description,
        'userId': userId,
      };

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        id: json['id'] is int
            ? json['id'] as int
            : int.tryParse('${json['id']}'),
        title: (json['title'] ?? '') as String,
        description: (json['body'] ?? '') as String,
        userId: json['userId'] is int
            ? json['userId'] as int
            : int.tryParse('${json['userId']}') ?? 1,
      );

  CourseModel copyWith({
    int? id,
    String? title,
    String? description,
    int? userId,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      userId: userId ?? this.userId,
    );
  }
}
