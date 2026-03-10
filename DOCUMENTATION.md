# EZHRM App Documentation

Welcome to the EZHRM project documentation. This document serves as a guide for the project's architecture, startup flow, navigation, and local storage mechanisms. You can navigate directly to the respective files by clicking on the links provided.

## Table of Contents

1. [Project Overview](#project-overview)
2. [Startup & Navigation Flow](#startup--navigation-flow)
3. [Core Screen Modules](#core-screen-modules)
   - [1. AppRouter (main.dart)](#1-approuter-maindart)
   - [2. Version Selection Module](#2-version-selection-module)
   - [3. App Selector Screen](#3-app-selector-screen-libapp_selector_screendart)
4. [Centralized Error Handling](#centralized-error-handling)
5. [Local Storage Mechanisms (SharedPreferences)](#local-storage-mechanisms-sharedpreferences)
6. [Environment Configuration](#environment-configuration)

---

## Project Overview

EZHRM consists of **two apps within one codebase**:

1. **Standard EZHRM**: The legacy implementation (`old_only`).
2. **Premium EZHRM**: A newly developed modular and cleaner implementation using modern BLoC architecture and GetIt dependency injection (`new_only`).

Depending on the employee's assigned access rights via the backend API, they may use the Standard app, the Premium app, or **Both**. The entry point dynamically delegates users based on their assigned version fetched from the backend.

---

## Startup & Navigation Flow

The app determines which interface to present the user based on their stored `app_version`.

```mermaid
graph TD
    A[App Launch: main.dart] --> B{SharedPreferences: 'app_version'?}
    B -- Empty/Null --> C[VersionSelectionScreen]
    B -- 'both' --> D[AppSelectorScreen]
    B -- 'new_only' --> E[Premium App Entry / NewAppEntry]
    B -- 'old_only' --> F[Standard App Entry / OldAppEntry]

    C -- Validates Email Via VersionSelectionBloc --> G{User Has Access To?}
    G -- Both --> D
    G -- New / Old --> B

    D -- User Selects Premium --> E
    D -- User Selects Standard --> F
```

---

## Core Screen Modules

### 1. AppRouter ([lib/main.dart](lib/main.dart))

**File Location:** `lib/main.dart`

**Working & Details:**

- **Initialization:** Uses `WidgetsFlutterBinding.ensureInitialized()` to spin up the Flutter engine. Calls `setupDependencies()` which sets up `getIt` for dependency injection.
- **`AppRouter` Widget:** Acts as the central traffic controller. It utilizes a `FutureBuilder` to asynchronously resolve the `_getSelectedVersion()` method by reading the `app_version` key from `SharedPreferences`.
- **Dependency Wrapping:** If the version dictates the Premium tier (`new_only`), it wraps the `NewAppEntry` in an enormous `MultiBlocProvider` establishing the state trees for all corresponding sub-modules (Attendance, Authentication, Leave, CSR, Task Management, Tracking, etc.).

**Navigation Strategy:**

- Pushes root routing depending solely on the local cache. If the local cache `app_version` is erased or empty, it natively defaults to pushing `VersionSelectionScreen` inside its dedicated single `BlocProvider`.

### 2. Version Selection Module

The Version Selection module is the most critical pipeline at startup for new sessions.

#### A. **View Layer:** [lib/VersionSelection/screen/version_selection_screen.dart](lib/VersionSelection/screen/version_selection_screen.dart)

- **Role:** Presents the UI for users opening the app for the very first time (or after clearing data). It identifies which app tier the exact user is enrolled in.
- **Features:**
  1. Manual Email input fields using `_emailController`.
  2. Google SSO Sign-in configured using the `google_sign_in` package scopes array (`['email', 'profile']`).
- **Functioning (`_handleGoogleSignIn`):**
  - Awaits `_googleSignIn.signIn()`.
  - Captures the account email and display name natively.
  - Automatically completely signs out of the Google session (`_googleSignIn.signOut()`) because Google is purely leveraged as an email verification bypass here, not a persistent API token login.
  - Re-routes the verified email into the `VersionSelectionBloc`.
- **Navigation (BlocListener):** Listens to `VersionSelectionState`. If validation is universally successful (`VersionSelectionSuccess`):
  - **Case 'both'**: Pushes exactly `MaterialPageRoute(builder: (_) => const AppSelectorScreen())` keeping this screen in the stack (so the user can tap Back to write another email).
  - **Case 'new_only' / 'old_only'**: Instantly clears the entire stack using `Navigator.of(context).pushAndRemoveUntil(AppRouter, false)` bypassing further selections.

#### B. **State Layer:** [lib/VersionSelection/bloc/version_selection_bloc.dart](lib/VersionSelection/bloc/version_selection_bloc.dart)

- **Role:** Business logic conduit between the View and the Network. Built upon the standard BLoC structure injecting `ApiService` and `ApiUrlConfig`.
- **Events (`version_selection_event.dart`):** Contains `CheckEmailVersion` mapped with string `email` and a boolean `isSocialLogin`.
- **Functioning (`_onCheckEmailVersion`):**
  - Triggers `emit(VersionSelectionLoading())` to show the spinner.
  - Constructs `method: 'POST'` targeting the endpoint concatenated dynamically (`${apiUrlConfig.checkVersion}?cron_key=${apiUrlConfig.cronKey}`).
  - Pushes payload `{'email': event.email}` to backend.
- **Data Flow & SharedPreferences Parsing:**
  - Standardizes the response (`response['data']['version_status']`).
  - Upon an active user hit: Secures `app_version` -> backend tier, `userEmail` -> input email, `is_social_login` -> bool flag natively to `SharedPreferences` instances.
  - Upon a failed hit (`Not exist` or 4xx block): Yields `VersionSelectionFailure` with the specific message propagated perfectly to the UI for Snackbar processing.

### 3. App Selector Screen ([lib/app_selector_screen.dart](lib/app_selector_screen.dart))

**File Location:** `lib/app_selector_screen.dart`

**Working & Details:**

- **Purpose:** Exclusively rendered when an individual is fetched as tier `'both'`. Prompt UI forcing a specific footprint pathway.
- **Structure:** Upgraded to a `StatefulWidget` to asynchronously pull from cache without blocking frames.
- **Functioning (`_fetchEmail`):** Within `initState`, polls the storage to populate the `String _userEmail` state visually rendering: _"You are logged in as xyz@domain.com and user account exist in both versions."_
- **Action Handlers (`_selectApp`):** Overrides the cache value `prefs.setString('app_version', 'new_only' | 'old_only')` and triggers a full app stack wipe `Navigator.of(context).pushAndRemoveUntil` restarting initialization towards `AppRouter` completely isolating the apps.
- **Action Handlers (`_goBack`):** Intercepts back-buttons via `PopScope` explicitly running `prefs.remove('app_version')` thereby resetting progress smoothly.

---

## Centralized Error Handling

- **Bloc Error Interception:** Almost all failures thrown by the `ApiService` (`SocketException`, `ClientException`) are trapped at the Bloc layer natively.
- **UI Error Visualization:** States mapped to `-Failure` patterns (e.g., `VersionSelectionFailure(message)`) trigger listeners on the views, rendering red-tinted `ScaffoldMessenger.of(context).showSnackBar` to halt processing.
- **Fatal Level Crashlytics:** Hooked directly into `main.dart` with `FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails)`.

---

## Local Storage Mechanisms (SharedPreferences)

SharedPreferences is securely utilized for configuration persistence routing. This matrix lists exclusively how local data is parsed throughout the startup processes.

| Storage Key       | Type    | Description                                                                                                                | File Managing Updates                                     |
| ----------------- | ------- | -------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| `app_version`     | String  | Identifies the exact route hierarchy (`new_only`, `old_only`, `both`). Dictates the root widget shown to the user on boot. | `version_selection_bloc.dart`, `app_selector_screen.dart` |
| `userEmail`       | String  | The authenticated, verified email belonging to the actor instance using the app.                                           | `version_selection_bloc.dart`                             |
| `is_social_login` | Boolean | True if the email was authenticated via Google bypass instead of OTP.                                                      | `version_selection_bloc.dart`                             |
| `display_name`    | String  | A cached name extracted solely from the Google SSO account mapping.                                                        | `version_selection_screen.dart`                           |

---

## Environment Configuration

The repository handles staging environment swaps securely via injected variables managed through `flutter_dotenv`.

This implementation is **fully automated** depending entirely on the compilation mode (via Flutter's `kReleaseMode` flag). The logic is handled instantly within the very first lines of `lib/main.dart`, nullifying the need for manual compiler flags like `--dart-define`.

- **`.env.testing`**: (Default Local file) Injected automatically anytime the app is run locally (e.g., `flutter run` or hitting Play inside your IDE). It loads variables overriding properties in `lib/Premium/Configuration/ApiUrlConfig.dart` towards development/testing servers (`*.bbills.win` etc.).
- **`.env.production`**: Injected automatically during Release compilation commands (e.g., `flutter build apk` or `flutter build appbundle`). Flutter evaluates `kReleaseMode = true` and perfectly swaps to connecting to the stable endpoints (`*.ezhrm.in` etc.) without requiring developer intervention.
- **Security Check:** All `.env*` formats are safely registered inside `.gitignore` securely dodging version control leakage entirely.
