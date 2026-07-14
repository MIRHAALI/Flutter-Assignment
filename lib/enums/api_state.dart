/// Represents the possible states of an API-backed operation
/// (fetching, adding, updating, or deleting a course). Kept as an enum,
/// consistent with how AuthState is used for authentication, so the UI can
/// react declaratively instead of juggling multiple booleans.
enum ApiState {
  idle,
  loading,
  success,
  empty,
  error,
}
