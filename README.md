# Flutter Auth App — Multi-Screen Authentication, Validation, Navigation & Course API (CRUD)

## Project Title
Flutter Multi-Screen Application: Authentication, Form Validation, Navigation & REST API CRUD Integration

## Student Information
- **Name:** Syeda Mirha Ali
- **Student ID:** se221058
- **Course / Section:** Mobile Application Development — 8A
- **Submission Date:** _[Add date here]_

## Branch Name
`feature/course-api-integration`

> All CRUD/API work for this extension was implemented on this branch, on
> top of the previously submitted authentication/navigation project.

---

## API Used
**JSONPlaceholder** — a free fake REST API for testing and prototyping.
Base URL: `https://jsonplaceholder.typicode.com`

### Documentation Followed
`https://jsonplaceholder.typicode.com/guide`

Since JSONPlaceholder has no real `/courses` resource, courses in this app
are modeled on top of its `/posts` resource, per the guide's instructions
on how to practice CRUD against the API:

| Course field  | JSONPlaceholder `/posts` field |
|---|---|
| `id`          | `id` |
| `title`       | `title` |
| `description` | `body` |
| `userId`      | `userId` |

Endpoints used:
- `GET /posts?_limit=10` — fetch course list
- `POST /posts` — add a course
- `PUT /posts/{id}` — update a course
- `DELETE /posts/{id}` — delete a course

> **Important note (documented JSONPlaceholder behavior):** JSONPlaceholder
> is a fake API — it returns realistic success responses (e.g. `POST`
> returns a fake new `id`, such as `101`) but **does not actually persist
> changes** server-side. This is expected/documented behavior. To still
> deliver a fully working CRUD experience, the `CourseController` updates
> its own in-memory course list after each successful API response, so the
> UI correctly reflects adds/edits/deletes even though the "backend"
> doesn't really save them.

---

## Overview
This project is a complete Flutter application demonstrating:
- User registration with real-time, rule-based password validation
- Login with a show/hide password toggle and "Remember Me" persistence
- A dashboard listing subjects, with logout functionality
- A subject detail screen showing a banner, description, and schedule
- **NEW:** A live "Courses" screen backed by a real REST API
  (JSONPlaceholder) with full Create / Read / Update / Delete support

The app follows a clean architecture split:

```
lib/
├── main.dart                         # App entry point, decides initial route
├── enums/
│   ├── gender.dart                   # Gender enum (+ label/value helpers)
│   ├── auth_state.dart               # AuthState enum for auth state machine
│   └── api_state.dart                # ApiState enum (loading/success/error) for CRUD
├── models/
│   ├── user_model.dart               # UserModel (JSON-serializable)
│   ├── subject_model.dart            # SubjectModel
│   └── course_model.dart             # CourseModel (maps to JSONPlaceholder /posts)
├── data/
│   └── subjects_data.dart            # Static subject list (Dashboard data source)
├── utils/
│   └── validators.dart               # Reusable Validators class (pure functions)
├── services/
│   ├── session_service.dart          # SharedPreferences wrapper (persistence)
│   └── course_service.dart           # ALL HTTP/API calls to JSONPlaceholder
├── controllers/
│   ├── auth_controller.dart          # AuthController - all auth business logic
│   └── course_controller.dart        # CourseController - CRUD logic + state handling
├── widgets/
│   └── custom_text_field.dart        # Reusable form field widget
└── screens/
    ├── registration_screen.dart
    ├── login_screen.dart
    ├── dashboard_screen.dart         # Now links to the Courses (Live API) screen
    ├── detail_screen.dart
    ├── courses_screen.dart           # NEW: list courses, loading/error/success states
    └── course_form_screen.dart       # NEW: shared Add/Edit course form
```

## Architecture Notes

### Existing (Auth / Navigation)
- **Validators class** (`utils/validators.dart`): all validation logic (empty
  field, email format, password rules, confirm-password match) lives here,
  completely separate from any widget.
- **AuthController** (`controllers/auth_controller.dart`): a `ChangeNotifier`
  that owns registration, login, auto-login and logout logic.
- **SessionService** (`services/session_service.dart`): wraps
  `SharedPreferences` for the local registered-user "database" and the
  persisted "Remember Me" session.
- **Enums**: `Gender` and `AuthState` replace magic strings/booleans.
- **Reusable widget**: `CustomTextField` is shared across forms.

### New (Course API / CRUD)
- **`CourseService`** (`services/course_service.dart`): the **only** class
  that knows about `http` or the JSONPlaceholder endpoints. It exposes
  `fetchCourses()`, `addCourse()`, `updateCourse()`, and `deleteCourse()`,
  each returning/accepting a `CourseModel` — no JSON or HTTP details leak
  outside this class.
- **`CourseController`** (`controllers/course_controller.dart`): a
  `ChangeNotifier` that calls `CourseService`, keeps the in-memory course
  list, and tracks an `ApiState` (`idle` / `loading` / `success` / `error`)
  plus an `errorMessage`. Screens only ever call its methods and read its
  state — never call `http` or `CourseService` directly.
- **`ApiState` enum** (`enums/api_state.dart`): drives what the Courses
  screen shows — a spinner while loading, the list on success, or a retry
  view on error.
- **`CoursesScreen`**: fetches and lists courses (title, id, description),
  shows a loading indicator while fetching, an error view with a "Retry"
  button on failure, pull-to-refresh, and per-item Edit/Delete actions.
  Deleting shows a confirmation dialog first.
- **`CourseFormScreen`**: single reusable form for both **Add** and **Edit**
  — pre-fills existing title/description when editing, validates required
  fields via the shared `Validators` class, and calls the appropriate
  `CourseController` method on submit.

## Features Implemented

### 1. Registration Screen
- First Name, Last Name, Email, Gender (dropdown), Password, Confirm Password
- Password rules enforced: min 6 characters, ≥1 uppercase letter, ≥1 special
  character
- Real-time validation plus a submit button disabled until the form is valid
- On success: success message shown, then navigates to Login Screen

### 2. Login Screen
- Email format validation with inline error messages
- Password field with an eye icon to show/hide the password
- "Remember Me" checkbox, persisted via `SharedPreferences`
- On success, navigates to Dashboard and passes the logged-in `UserModel`

### 3. Dashboard Screen
- Displays the logged-in user's name and an avatar placeholder
- Dynamic list of subjects: Mobile App Development, Software
  Re-engineering, Management Information Systems (MIS)
- **NEW:** "Courses (Live API)" card that opens the live API-backed
  Courses screen
- Tapping a subject navigates to the Detail screen
- Logout button clears the session and returns to the Login screen

### 4. Detail Screen
- Subject name, banner placeholder, description, and schedule details

### 5. Courses Screen (NEW — Read)
- Fetches courses from `GET /posts?_limit=10` on JSONPlaceholder
- Shows a loading indicator while fetching
- Displays title, id, and description for each course
- Shows a dedicated error view (with Retry) if the request fails
- Pull-to-refresh support

### 6. Add Course (NEW — Create)
- Floating action button opens the Add Course form
- Sends `POST /posts` with the new title/description
- Updates the UI (list) immediately after a successful response

### 7. Edit Course (NEW — Update)
- Edit icon on each course opens the same form, pre-filled with existing
  data
- Sends `PUT /posts/{id}` with the updated fields
- Reflects the change in the list immediately after success

### 8. Delete Course (NEW — Delete)
- Delete icon on each course shows a confirmation dialog first
- Sends `DELETE /posts/{id}`
- Removes the item from the list immediately after a successful response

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

### Working on the feature branch
```bash
git checkout -b feature/course-api-integration
# make/verify your changes
git add .
git commit -m "Integrate JSONPlaceholder REST API with full CRUD for courses"
git push -u origin feature/course-api-integration
```

### Demo flow
1. Register a new account on the Registration screen.
2. Log in (optionally check "Remember Me").
3. On the Dashboard, tap **"Courses (Live API)"**.
4. Watch the loading indicator, then see the live course list.
5. Tap **+** to add a course, the **pencil** icon to edit one, or the
   **trash** icon to delete one (confirmation dialog shown first).
6. Pull down to refresh the list from the API at any time.

## Screenshots
_Add screenshots of each screen here before submitting, e.g.:_

| Registration | Login | Dashboard |
|---|---|---|
| ![Registration](screenshots/registration.png) | ![Login](screenshots/login.png) | ![Dashboard](screenshots/dashboard.png) |

| Courses (Loading) | Courses (List) | Add/Edit Course | Delete Confirmation |
|---|---|---|---|
| ![Courses Loading](screenshots/courses_loading.png) | ![Courses List](screenshots/courses_list.png) | ![Course Form](screenshots/course_form.png) | ![Delete Confirm](screenshots/delete_confirm.png) |

> Create a `screenshots/` folder in the project root, add your PNG/JPG
> captures from an emulator or device, and update the file names above to
> match.

## Notes
- Registered users and the "Remember Me" session are stored locally on the
  device via `shared_preferences` — there is no external backend for
  authentication.
- Course data is fetched live from JSONPlaceholder; since it's a fake API,
  changes are reflected in the app's local state but are not truly
  persisted server-side (see the note under **API Used** above).
- This code was written and reviewed for correctness in an environment
  without the Flutter SDK or network access to pub.dev installed, so it
  has not been compiled with `flutter analyze` / `flutter run` before
  packaging. Please run `flutter pub get` and `flutter run` first and note
  any environment-specific errors in your submission if encountered.
