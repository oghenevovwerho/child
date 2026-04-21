# Child — Student Academic Companion

A polished Flutter student companion app for managing academics: subjects, assignments, grades, schedule, and profile. Built with Flutter 3.x, flutter_bloc for state management, go_router for navigation, and full light/dark theme support.

---

## Features

| Feature | Description |
|---|---|
| **Dashboard** | Greeting card, today's schedule, upcoming assignments, stats (GPA, attendance, subjects) |
| **Subjects** | Grid of all enrolled subjects with grade percentage and attendance |
| **Subject Detail** | Per-subject grade progress, topics, recent grades, and assignments |
| **Assignments** | Filterable list (all / pending / submitted / graded) with due dates and priorities |
| **Assignment Detail** | Full description, status, score, teacher feedback, submit action |
| **Grades** | Overall GPA card, subject bar chart (fl_chart), and recent grade entries |
| **Schedule** | Day-by-day weekly timetable with live "Now" indicator |
| **Notifications** | Read/unread notifications with mark-all-read |
| **Profile** | Student overview, circular GPA & attendance indicators, per-subject progress bars |
| **Settings** | Three-way theme picker (Light / Dark / System), notification toggles, GPA Calculator |
| **GPA Calculator** | Interactive tool — add courses, pick grades, enter credits, calculate cumulative GPA |

---

## Tech Stack

| Concern | Package |
|---|---|
| State management | `flutter_bloc` 8.x + `bloc` 8.x |
| Navigation | `go_router` 13.x |
| Charts | `fl_chart` |
| Progress indicators | `percent_indicator` |
| Fonts | `google_fonts` (Poppins + Inter) |
| Animations | `shimmer`, `lottie` |
| Persistence | `shared_preferences` (theme) |
| Utilities | `intl`, `equatable`, `uuid` |

---

## Project Structure

```
lib/
├── main.dart                          # App entry — MaterialApp.router + ThemeBloc
├── core/
│   ├── router/
│   │   └── app_router.dart            # go_router with ShellRoute + all routes
│   ├── theme/
│   │   ├── app_theme.dart             # Full ThemeData for light + dark (all widgets)
│   │   └── theme_bloc.dart            # ThemeBloc — persists mode via SharedPreferences
│   ├── utils/
│   │   ├── app_icons.dart             # Platform-aware icons (CupertinoIcons / Material)
│   │   └── app_models.dart            # Data models + DummyData
│   └── widgets/
│       └── app_widgets.dart           # Shared: EmptyState, ErrorState, ShimmerCard, AppCard…
└── features/
    ├── auth/
    │   └── presentation/screens/      # SplashScreen, LoginScreen
    ├── dashboard/
    │   └── presentation/
    │       ├── bloc/                  # DashboardBloc
    │       ├── screens/               # DashboardScreen, MainShellScreen
    │       └── widgets/               # GreetingHeader, StatCard, AssignmentCard, ScheduleTile
    ├── subjects/
    │   └── presentation/
    │       ├── bloc/                  # SubjectsBloc
    │       └── screens/               # SubjectsScreen, SubjectDetailScreen
    ├── assignments/
    │   └── presentation/
    │       ├── bloc/                  # AssignmentsBloc
    │       └── screens/               # AssignmentsScreen, AssignmentDetailScreen
    ├── grades/
    │   └── presentation/
    │       ├── bloc/                  # GradesBloc
    │       └── screens/               # GradesScreen
    ├── schedule/
    │   └── presentation/
    │       ├── bloc/                  # ScheduleBloc
    │       └── screens/               # ScheduleScreen
    ├── notifications/
    │   └── presentation/
    │       ├── bloc/                  # NotificationsBloc
    │       └── screens/               # NotificationsScreen
    ├── profile/
    │   └── presentation/
    │       ├── bloc/                  # ProfileBloc
    │       └── screens/               # ProfileScreen
    └── settings/
        └── presentation/screens/      # SettingsScreen, GpaCalculatorScreen
```

---

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.10 (tested with 3.41.x)
- Dart ≥ 3.0
- Android Studio / Xcode (for device/emulator)

### Install & Run

```bash
# Clone or extract the project
cd child

# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run

# Run on iOS simulator
flutter run -d iPhone

# Run on Android emulator
flutter run -d emulator
```

### Run Tests

```bash
# Run all unit tests
flutter test

# Run with coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### Build Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## Architecture

The app follows a **Feature-First Clean Architecture** pattern:

```
Presentation  →  BLoC  →  (Repository/Domain)  →  Data
```

Each feature owns its own:
- **BLoC** — events, states, business logic
- **Screens** — full-page widgets, wired to BLoC via `BlocProvider`/`BlocBuilder`
- **Widgets** — reusable sub-components scoped to the feature

Global concerns (theme, router, models, shared widgets) live in `core/`.

### State Management

Every feature uses the **`flutter_bloc`** pattern:

```
Event  →  [BLoC]  →  State
```

All states extend `Equatable` for efficient rebuild comparison. BLoCs are provided at the screen level (not globally, except `ThemeBloc`).

### Navigation

`go_router` with a `ShellRoute` drives the bottom navigation. Deep links such as `/main/subjects/sub1` and `/main/assignments/a1` are supported. Full-screen routes (Notifications, Settings) sit above the shell.

```
/                        → SplashScreen
/login                   → LoginScreen
/notifications           → NotificationsScreen  (above shell)
/settings                → SettingsScreen        (above shell)
/main/dashboard          → DashboardScreen
/main/subjects           → SubjectsScreen
/main/subjects/:id       → SubjectDetailScreen
/main/assignments        → AssignmentsScreen
/main/assignments/:id    → AssignmentDetailScreen
/main/grades             → GradesScreen
/main/schedule           → ScheduleScreen
/main/profile            → ProfileScreen
```

### Theming

`AppTheme` provides fully-specified `ThemeData` for **every** Material 3 widget component — AppBar, Card, Button (Elevated/Outlined/Text), TextField, NavigationBar, Chip, Switch, Checkbox, TabBar, FAB, Dialog, BottomSheet, ListTile, Divider, ProgressIndicator, Slider, SnackBar.

Both `lightTheme` and `darkTheme` are registered on `MaterialApp.router`. `ThemeBloc` persists the user's choice via `SharedPreferences`.

### Platform-Aware Icons

`AppIcons` detects the platform at runtime (`dart:io Platform.isIOS`) and returns `CupertinoIcons` on iOS/macOS and `Icons` (Material) on Android/other. Example:

```dart
Icon(AppIcons.home)        // CupertinoIcons.house_fill on iOS
                           // Icons.home_rounded on Android
```

---

## Design

- **Primary colour**: `#2E7D32` (Material Green 800)
- **Typography**: Poppins (headings/titles) + Inter (body/labels)
- **Design system**: Material 3 with `useMaterial3: true`
- **Card style**: Zero elevation, subtle 1px border, 16px corner radius
- **Dark mode**: Full adaptive palette — backgrounds, cards, text, borders all adapt

---

## Extending

### Adding a new feature

1. Create `lib/features/<name>/presentation/bloc/<name>_bloc.dart`
2. Create `lib/features/<name>/presentation/screens/<name>_screen.dart`
3. Add the route to `lib/core/router/app_router.dart`
4. Add a nav destination to `MainShellScreen` (if it's a tab)

### Connecting a real backend

Replace the `DummyData` calls in each BLoC with repository calls. The BLoC interface (events/states) doesn't change — only the data source.

---

## License

MIT — free to use, modify, and distribute.
