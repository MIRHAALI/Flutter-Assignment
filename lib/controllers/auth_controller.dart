import 'package:flutter/foundation.dart';
import '../enums/auth_state.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';

/// Controller layer that owns all authentication business logic:
/// registration, login/credential checking, session persistence and
/// logout. Screens only ever call these methods and read [state] /
/// [currentUser] / [errorMessage] - they never touch SharedPreferences or
/// validation rules directly.
class AuthController extends ChangeNotifier {
  final SessionService _sessionService;

  AuthController({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  AuthState _state = AuthState.unauthenticated;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthState get state => _state;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;

  /// Registers a new user. Returns true on success, false if the email is
  /// already registered.
  Future<bool> register(UserModel user) async {
    final saved = await _sessionService.saveRegisteredUser(user);
    if (!saved) {
      _errorMessage = 'An account with this email already exists.';
      notifyListeners();
    }
    return saved;
  }

  /// Attempts to log in with [email] / [password]. On success updates
  /// [state] to authenticated, stores [currentUser], and persists the
  /// session if [rememberMe] is true.
  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _state = AuthState.authenticating;
    notifyListeners();

    final users = await _sessionService.getRegisteredUsers();
    UserModel? match;
    for (final u in users) {
      if (u.email.toLowerCase() == email.toLowerCase() &&
          u.password == password) {
        match = u;
        break;
      }
    }

    if (match == null) {
      _state = AuthState.error;
      _errorMessage = 'Invalid email or password.';
      notifyListeners();
      return false;
    }

    _currentUser = match;
    _state = AuthState.authenticated;
    _errorMessage = null;
    await _sessionService.saveSession(match.email, rememberMe);
    notifyListeners();
    return true;
  }

  /// Checks for a persisted "Remember Me" session on app startup and, if
  /// found, restores it automatically.
  Future<bool> tryAutoLogin() async {
    final email = await _sessionService.getPersistedSessionEmail();
    if (email == null) return false;

    final users = await _sessionService.getRegisteredUsers();
    final match = users.where(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );
    if (match.isEmpty) return false;

    _currentUser = match.first;
    _state = AuthState.authenticated;
    notifyListeners();
    return true;
  }

  /// Logs the current user out and clears any persisted session.
  Future<void> logout() async {
    await _sessionService.clearSession();
    _currentUser = null;
    _state = AuthState.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }
}
