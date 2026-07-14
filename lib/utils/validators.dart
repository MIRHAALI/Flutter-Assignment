/// Centralized, reusable validation logic.
///
/// Keeping all validation rules here (instead of inline inside widgets)
/// means the rules are defined once, are easy to unit test, and are shared
/// identically between the Registration and Login screens.
class Validators {
  Validators._();

  static final RegExp _emailRegex =
      RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,4}$');

  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');

  static final RegExp _specialCharRegex =
      RegExp(r'''[!@#$&*~%^()\-_=+{}\[\]|:;"'<>,.?/\\]''');

  /// Generic "field must not be empty" check, reused by any required field
  /// (first name, last name, etc).
  static String? validateEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates that [value] is a syntactically correct email address.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Enforces password security rules:
  /// - minimum 6 characters
  /// - at least 1 uppercase letter
  /// - at least 1 special character
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    if (!_uppercaseRegex.hasMatch(value)) {
      return 'Password must contain at least 1 uppercase letter';
    }
    if (!_specialCharRegex.hasMatch(value)) {
      return 'Password must contain at least 1 special character';
    }
    return null;
  }

  /// Confirms that [value] matches the original [password].
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Convenience boolean helpers - useful for enabling/disabling a submit
  /// button in real time without needing a BuildContext / FormState.
  static bool isEmailValid(String value) => validateEmail(value) == null;
  static bool isPasswordValid(String value) => validatePassword(value) == null;
  static bool isConfirmPasswordValid(String value, String password) =>
      validateConfirmPassword(value, password) == null;
  static bool isNotEmpty(String value) => value.trim().isNotEmpty;
}
