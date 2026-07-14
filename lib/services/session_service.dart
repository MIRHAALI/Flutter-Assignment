import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Wraps SharedPreferences so persistence details never leak into the
/// controller or UI layers. Responsible for two things:
///   1. Storing the small local "database" of registered users.
///   2. Persisting the current session (for "Remember Me").
class SessionService {
  static const _kRegisteredUsersKey = 'registered_users';
  static const _kSessionEmailKey = 'session_email';
  static const _kRememberMeKey = 'remember_me';

  /// Returns all registered users from local storage.
  Future<List<UserModel>> getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kRegisteredUsersKey) ?? [];
    return raw
        .map((e) => UserModel.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  /// Adds a new user to the local "database". Returns false if an account
  /// with that email already exists.
  Future<bool> saveRegisteredUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getRegisteredUsers();

    final alreadyExists = users.any(
      (u) => u.email.toLowerCase() == user.email.toLowerCase(),
    );
    if (alreadyExists) return false;

    users.add(user);
    await prefs.setStringList(
      _kRegisteredUsersKey,
      users.map((u) => jsonEncode(u.toJson())).toList(),
    );
    return true;
  }

  /// Persists the logged-in session (basic level: remembers the email so
  /// the app can auto sign-in on next launch).
  Future<void> saveSession(String email, bool rememberMe) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRememberMeKey, rememberMe);
    if (rememberMe) {
      await prefs.setString(_kSessionEmailKey, email);
    } else {
      await prefs.remove(_kSessionEmailKey);
    }
  }

  /// Returns the persisted session's email, or null if there is none.
  Future<String?> getPersistedSessionEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_kRememberMeKey) ?? false;
    if (!rememberMe) return null;
    return prefs.getString(_kSessionEmailKey);
  }

  /// Clears the active session (used on logout).
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSessionEmailKey);
    await prefs.setBool(_kRememberMeKey, false);
  }
}
