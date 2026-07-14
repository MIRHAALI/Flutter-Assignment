# Flutter Auth App — Multi-Screen Authentication, Validation & Navigation

## Project Title
Flutter Multi-Screen Application: Authentication, Form Validation & Navigation

## Student Information
- **Name:** _[Add your full name here]_
- **Student ID:** _[Add your student ID here]_
- **Course / Section:** _[Add course/section here]_
- **Submission Date:** _[Add date here]_

> ⚠️ Please fill in the fields above before submitting.

---

## Overview
This project is a complete 4-screen Flutter application demonstrating:
- User registration with real-time, rule-based password validation
- Login with a show/hide password toggle and "Remember Me" persistence
- A dashboard listing subjects, with logout functionality
- A subject detail screen showing a banner, description, and schedule

The app follows a clean architecture split:

```
lib/
├── main.dart                      # App entry point, decides initial route
├── enums/
│   ├── gender.dart                # Gender enum (+ label/value helpers)
│   └── auth_state.dart            # AuthState enum for auth state machine
├── models/
│   ├── user_model.dart            # UserModel (JSON-serializable)
│   └── subject_model.dart         # SubjectModel
├── data/
│   └── subjects_data.dart         # Static subject list (Dashboard data source)
├── utils/
│   └── validators.dart            # Reusable Validators class (pure functions)
├── services/
│   └── session_service.dart       # SharedPreferences wrapper (persistence)
├── controllers/
│   └── auth_controller.dart       # AuthController - all auth business logic
├── widgets/
│   └── custom_text_field.dart     # Reusable form field widget
└── screens/
    ├── registration_screen.dart
    ├── login_screen.dart
    ├── dashboard_screen.dart
    └── detail_screen.dart
```

## Architecture Notes
- **Validators class** (`utils/validators.dart`): all validation logic (empty
  field, email format, password rules, confirm-password match) lives here,
  completely separate from any widget. Screens call these methods; they
  never re-implement a regex inline.
- **AuthController** (`controllers/auth_controller.dart`): a `ChangeNotifier`
  that owns registration, login, auto-login and logout logic. It is the
  only layer that talks to `SessionService`. Screens only call its public
  methods and read `state` / `currentUser` / `errorMessage`.
- **SessionService** (`services/session_service.dart`): wraps
  `SharedPreferences` to (1) store a small local "database" of registered
  users as JSON, and (2) persist the active session's email when
  "Remember Me" is checked, so the session survives an app restart.
- **Enums**: `Gender` (registration dropdown) and `AuthState`
  (unauthenticated / authenticating / authenticated / error) replace magic
  strings/booleans throughout the app.
- **Reusable widget**: `CustomTextField` is shared by both the Registration
  and Login screens to keep field styling and validation display
  consistent.

## Features Implemented

### 1. Registration Screen
- First Name, Last Name, Email, Gender (dropdown), Password, Confirm Password
- Password rules enforced: min 6 characters, ≥1 uppercase letter, ≥1 special
  character
- Real-time validation (`AutovalidateMode.onUserInteraction`) plus a submit
  button that stays disabled until every rule (including confirm-password
  match) passes
- On success: success message shown, then navigates to Login Screen

### 2. Login Screen
- Email format validation with inline error messages
- Password field with an eye icon to show/hide the password
- "Remember Me" checkbox; if checked, the session is persisted via
  `SharedPreferences` and restored automatically on next app launch
- Validates credentials against the locally registered accounts; on
  success navigates to the Dashboard and passes the logged-in `UserModel`

### 3. Dashboard Screen
- Displays the logged-in user's name and an avatar placeholder
- Dynamic list of subjects: Mobile App Development, Software
  Re-engineering, Management Information Systems (MIS)
- Tapping a subject navigates to the Detail screen, passing the selected
  `SubjectModel`
- Logout button clears the session and returns to the Login screen

### 4. Detail Screen
- Subject name shown prominently in the app bar and body
- Banner placeholder (colored icon banner per subject)
- Description of course content/objectives
- Schedule details (day/time/room)

## Getting Started

This repository ships only the `lib/` source, `pubspec.yaml`, and this
README — platform folders (`android/`, `ios/`, etc.) are generated locally
so the project always matches your installed Flutter SDK version.

1. Make sure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
2. Create a fresh Flutter project shell, then copy this project's files in:
   ```bash
   flutter create flutter_auth_app
   cd flutter_auth_app
   # copy this repo's lib/ folder and pubspec.yaml into the new project,
   # overwriting the generated ones
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Demo flow
1. Register a new account on the Registration screen.
2. Log in with the same email/password on the Login screen (optionally
   check "Remember Me").
3. Browse subjects on the Dashboard and tap one to see its details.
4. Use the logout icon in the Dashboard's app bar to sign out.

## Screenshots
_Add screenshots of each screen here before submitting, e.g.:_

| Registration | Login | Dashboard | Detail |
|---|---|---|---|
| ![Registration](screenshots/registration.png) | ![Login](screenshots/login.png) | ![Dashboard](screenshots/dashboard.png) | ![Detail](screenshots/detail.png) |

> Create a `screenshots/` folder in the project root, add your PNG/JPG
> captures from an emulator or device, and update the file names above to
> match.

## Notes
- Registered users and the "Remember Me" session are stored locally on
  the device via `shared_preferences` — there is no external backend.
- This code was written and reviewed for correctness in an environment
  without the Flutter SDK installed, so it has not been compiled with
  `flutter analyze` / `flutter run` before packaging. Please run
  `flutter pub get` and `flutter run` first and open an issue/note in
  your submission if you hit any environment-specific errors.
