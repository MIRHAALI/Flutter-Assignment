import '../enums/gender.dart';

/// Plain data model representing a registered / logged-in user.
/// Kept free of any UI or Flutter widget logic (separation of concerns).
class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final Gender gender;
  final String password;

  const UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.password,
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'gender': gender.value,
        'password': password,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        email: json['email'] as String,
        gender: GenderX.fromValue(json['gender'] as String),
        password: json['password'] as String,
      );

  /// Returns a copy without the password - useful when only display data
  /// needs to be passed forward (e.g. to Dashboard) without carrying the
  /// secret around unnecessarily.
  UserModel copyWithoutSensitiveData() => UserModel(
        firstName: firstName,
        lastName: lastName,
        email: email,
        gender: gender,
        password: '',
      );
}
