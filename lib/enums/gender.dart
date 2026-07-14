/// Represents the gender options available on the registration form.
enum Gender { male, female, other }

/// Convenience helpers so the UI layer never has to hard-code label strings
/// or parsing logic in more than one place.
extension GenderX on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
    }
  }

  /// Persist-friendly value (used when saving/reading from local storage).
  String get value => name;

  static Gender fromValue(String value) {
    return Gender.values.firstWhere(
      (g) => g.name == value,
      orElse: () => Gender.other,
    );
  }
}
