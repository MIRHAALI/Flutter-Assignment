# Flutter Auth App — Auth, Navigation, REST CRUD, Offline Cache & Repository Pattern

## Project Title
Flutter Multi-Screen Application: Authentication, Form Validation, Navigation, REST API CRUD, Offline Persistence & Repository Architecture

## Student Information
- **Name:** Syeda Mirha Ali
- **Student ID:** se221058
- **Course / Section:** Mobile Application Development — 8A
- **Submission Date:** _[Add date here]_

## Branch Name
`feature/offline-cache-and-state-manangement`

> This branch builds on top of `feature/course-api-integration` and adds
> offline support, a repository-pattern data layer, `provider`-based state
> management, and optimistic UI updates.

---

## Tools & Packages Used

| Package | Purpose |
|---|---|
| `http` | HTTP client used exclusively inside `CourseService` to call JSONPlaceholder |
| `provider` | State management — exposes `CourseController` (a `ChangeNotifier`) to the widget tree via `ChangeNotifierProvider`, consumed with `context.watch` / `context.read` |
| `hive` + `hive_flutter` | Local, offline persistence for the course cache. Chosen over `sqflite` because courses are simple JSON-like records with no relational queries, so Hive's key-value box model is a lighter-weight fit; chosen over plain `SharedPreferences` because Hive handles structured `List<Map>` data natively and performs better for larger cached lists |
| `shared_preferences` | Unchanged from the base project — stores the registered-user "database" and the "Remember Me" session |

## API Used
**JSONPlaceholder** (`https://jsonplaceholder.typicode.com`), courses modeled
on its `/posts` resource (`title` ↔ `title`, `description` ↔ `body`).
Documentation followed: `https://jsonplaceholder.typicode.com/guide`.
(Endpoint details unchanged from the previous branch — see that section
below under **Course API mapping**.)

---

## Architecture — Repository Pattern

This extension enforces a strict one-directional data flow:

```
UI (CoursesScreen / CourseFormScreen)
   │  reads state via context.watch<CourseController>()
   │  calls methods via context.read<CourseController>()
   ▼
State Management (CourseController — ChangeNotifier, provided via `provider`)
   │  tracks ApiState (idle/loading/success/empty/error), the course list,
   │  the offline flag, the search query, and applies optimistic updates
   ▼
Repository (CourseRepository)
   │  decides: try the API; on failure, fall back to the local cache;
   │  after successful mutations, re-syncs the local cache
   ▼          ▼
API Service          Local Database
(CourseService)      (CourseLocalDataSource, Hive)
HTTP calls ONLY.      Read/write the cached course list ONLY.
Knows nothing         Knows nothing about HTTP or JSONPlaceholder.
about caching.
```

```
lib/
├── main.dart                          # Initializes Hive, then runs the app
├── enums/
│   ├── gender.dart
│   ├── auth_state.dart
│   └── api_state.dart                 # idle / loading / success / empty / error
├── models/
│   ├── user_model.dart
│   ├── subject_model.dart
│   └── course_model.dart              # maps to JSONPlaceholder /posts
├── data/
│   ├── subjects_data.dart
│   └── local/
│       └── course_local_data_source.dart   # NEW: Hive-backed cache, storage-only
├── repositories/
│   ├── course_repository.dart         # NEW: API-vs-cache decision logic, cache sync
│   └── course_fetch_result.dart       # NEW: {courses, isFromCache} wrapper
├── utils/
│   └── validators.dart
├── services/
│   ├── session_service.dart
│   └── course_service.dart            # HTTP calls ONLY (unchanged responsibility)
├── controllers/
│   ├── auth_controller.dart
│   └── course_controller.dart         # REWRITTEN: repository-backed, optimistic
│                                        # updates, offline flag, search filter
├── widgets/
│   └── custom_text_field.dart
└── screens/
    ├── registration_screen.dart
    ├── login_screen.dart
    ├── dashboard_screen.dart
    ├── detail_screen.dart
    ├── courses_screen.dart            # REWRITTEN: uses `provider`, search bar,
    │                                    # offline banner, empty-state UI
    └── course_form_screen.dart        # unchanged - already used the controller's
                                         # public API, which stayed stable
```

### 1. Offline Data Persistence
- `CourseLocalDataSource` wraps a Hive box (`courses_box`) and stores the
  fetched course list as plain `List<Map>` data (no code-generated
  `TypeAdapter` needed, since Hive natively supports JSON-like structures).
- `CourseRepository.getCourses()` always tries the API first. On success it
  immediately calls `cacheCourses()` to persist the fresh data. If the API
  call throws (e.g. no internet), it falls back to
  `getCachedCourses()` and returns that instead, flagging the result as
  `isFromCache: true`.
- Every successful add/update/delete also re-syncs the cache
  (`syncCacheWith`), so data stays synchronized locally whenever the
  internet is available.
- The Courses screen shows an amber **"You're offline — showing last saved
  data"** banner whenever `isFromCache` is true.

### 2. State Management Upgrade (Provider)
- `CoursesScreen` now wraps its content in a
  `ChangeNotifierProvider<CourseController>` instead of manually calling
  `addListener` / `removeListener` / `setState` (the pattern used in the
  previous branch).
- The UI reads state with `context.watch<CourseController>()` (rebuilds
  automatically on changes) and triggers actions with
  `context.read<CourseController>()` (no rebuild needed for the call
  itself).
- `ApiState` now includes `empty` in addition to `idle` / `loading` /
  `success` / `error`, so an empty course list is handled as its own
  explicit UI state (distinct from a search producing zero matches, which
  is handled inside the `success` branch).
- All business logic (filtering, optimistic updates, cache decisions)
  lives in `CourseController` / `CourseRepository`; the widgets only
  describe what to render for each state.

### 3. Repository Pattern
- `CourseService` was trimmed down to HTTP-only responsibilities — it has
  no knowledge of Hive or offline fallback logic.
- `CourseLocalDataSource` was trimmed down to storage-only responsibilities
  — it has no knowledge of HTTP.
- `CourseRepository` is the only class that imports both, and is the only
  place that decides "network or cache?" — keeping each layer modular,
  testable, and reusable independently of the others.

### 4. Optimistic UI Updates
- **Add:** a temporary course (negative id) is inserted into the list and
  rendered immediately (with a small spinner instead of an id, and its
  Edit/Delete actions disabled while syncing) before the API call
  resolves. On success it's replaced with the confirmed server record; on
  failure it's removed and an error snackbar is shown.
- **Update:** the edited values are applied to the list immediately; on
  API failure the previous version is restored and an error is shown.
- **Delete:** the course is removed from the list immediately (with a
  confirmation dialog shown beforehand); on API failure it's re-inserted
  at its original position and an error is shown.
- Because `provider` propagates `notifyListeners()` synchronously to the
  UI, the interface stays responsive throughout — the user never waits on
  a spinner for these three actions.

### 5. UX Improvements Implemented
- **Pull-to-refresh** on the course list (`RefreshIndicator`).
- **Search/filter** field above the list, filtering by title or
  description in real time via `CourseController.setSearchQuery`.
- **Empty-state UI**: a dedicated view (icon + message) when there are no
  courses at all, distinct from "no search matches" messaging.
- **Offline banner** with a clear, non-intrusive indicator when showing
  cached data instead of live data.
- Loading indicators for the initial fetch and for individual
  syncing/optimistic items (small spinner instead of the id chip).

---

## Course API Mapping (for reference)
| Course field  | JSONPlaceholder `/posts` field |
|---|---|
| `id`          | `id` |
| `title`       | `title` |
| `description` | `body` |
| `userId`      | `userId` |

Endpoints: `GET /posts?_limit=10`, `POST /posts`, `PUT /posts/{id}`,
`DELETE /posts/{id}`. As documented by JSONPlaceholder, write operations
return realistic success responses but do not persist server-side — this
is exactly why the repository/local-cache layer exists, so the app's own
state (and offline cache) is the actual source of truth for what the user
sees.

---

## Getting Started

This repository ships only the `lib/` source, `pubspec.yaml`, and this
README — platform folders (`android/`, `ios/`, etc.) are generated locally
so the project always matches your installed Flutter SDK version.

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install).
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
git checkout -b feature/offline-cache-and-state-manangement
# make/verify your changes
git add .
git commit -m "Add offline cache, repository pattern, provider state management, optimistic updates"
git push -u origin feature/offline-cache-and-state-manangement
```

### Demo flow
1. Register/log in as before, then open **"Courses (Live API)"** from the
   Dashboard.
2. Watch the list load from the API (and get cached locally).
3. Turn off your device/emulator's internet connection and pull-to-refresh
   (or restart the app) — the offline banner appears and the last cached
   list is shown instead of an error.
4. Turn internet back on, refresh — the banner disappears and live data
   reloads (re-syncing the cache).
5. Add a course — it appears instantly with a small spinner, then settles
   once the server confirms.
6. Edit or delete a course — the change is reflected immediately; try
   disabling internet first to see the rollback behavior on failure.
7. Use the search field to filter the list by title/description.

## Screenshots
_Add screenshots of each screen/state here before submitting, e.g.:_

| Registration | Login | Dashboard |
|---|---|---|
| ![Registration](screenshots/registration.png) | ![Login](screenshots/login.png) | ![Dashboard](screenshots/dashboard.png) |

| Courses (Online) | Courses (Offline banner) | Empty State | Search/Filter |
|---|---|---|---|
| ![Courses Online](screenshots/courses_online.png) | ![Courses Offline](screenshots/courses_offline.png) | ![Empty State](screenshots/empty_state.png) | ![Search](screenshots/search_filter.png) |

| Add Course (optimistic) | Edit Course | Delete Confirmation |
|---|---|---|
| ![Add Optimistic](screenshots/add_optimistic.png) | ![Edit Course](screenshots/edit_course.png) | ![Delete Confirm](screenshots/delete_confirm.png) |

> Create a `screenshots/` folder in the project root, add your PNG/JPG
> captures from an emulator or device, and update the file names above to
> match.

## Notes
- Registered users and the "Remember Me" session still use
  `shared_preferences` and are unrelated to the course offline cache.
- This code was written and reviewed for correctness in an environment
  without the Flutter SDK or network access to pub.dev, so it has not been
  compiled with `flutter analyze` / `flutter run` before packaging. Please
  run `flutter pub get` and `flutter run` first and note any
  environment-specific errors in your submission if encountered.
