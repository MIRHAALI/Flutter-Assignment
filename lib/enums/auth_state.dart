/// Represents the possible states of the authentication flow.
/// Using an enum keeps the AuthController's state machine explicit and
/// avoids magic booleans/strings scattered across the UI.
enum AuthState {
  unauthenticated,
  authenticating,
  authenticated,
  error,
}
