# DVLD — Driving & Vehicle License Department Management System

![Dart SDK](https://img.shields.io/badge/Dart-%5E3.11.4-0175C2?logo=dart)
![Version](https://img.shields.io/badge/Version-1.0.0%2B1-blue)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-informational)
![State Management](<https://img.shields.io/badge/State%20Management-flutter__bloc%20(Cubit)-02569B>)
![Database](<https://img.shields.io/badge/Database-SQLite%20(%2B%20FFI)-003B57>)

A cross-platform Flutter application implementing a **Driving & Vehicle License Department (DVLD)** management system using **Clean Architecture**, **Cubit (`flutter_bloc`)**, **GetIt**, **GoRouter**, **Dartz (`Either<Failure, T>`)**, and local **SQLite** persistence (`sqflite` / `sqflite_common_ffi`).

---

## Table of Contents

- [Project Overview](#project-overview)
- [Key Features](#key-features)
- [Screenshots and UI Preview](#screenshots-and-ui-preview)
- [Technologies and Dependencies](#technologies-and-dependencies)
- [Architecture Overview](#architecture-overview)
- [Architectural Diagrams](#architectural-diagrams)
- [Project Structure](#project-structure)
- [Feature Documentation](#feature-documentation)
- [Database Documentation](#database-documentation)
- [Application Workflows](#application-workflows)
- [Prerequisites](#prerequisites)
- [Installation and Setup](#installation-and-setup)
- [Environment Configuration](#environment-configuration)
- [Running the Application](#running-the-application)
- [Testing](#testing)
- [Code Quality and Standards](#code-quality-and-standards)
- [Build and Release](#build-and-release)
- [Contributing](#contributing)
- [Known Issues and Limitations](#known-issues-and-limitations)
- [Roadmap](#roadmap)
- [License](#license)
- [Author and Contact](#author-and-contact)

---

## Project Overview

DVLD digitizes the end-to-end administrative operations of a driver licensing office in an offline-first desktop/mobile Flutter application backed by a relational SQLite database (`dvld_database.db`).

It solves the problem of coordinating interdependent licensing workflows—person identity records, system user accounts, multi-stage driving license applications, sequential test scheduling and evaluation, local and international license issuance, renewals, lost/damaged replacements, and license detainment/release—while enforcing referential integrity (`PRAGMA foreign_keys = ON`) and transactional consistency across related tables.

---

## Key Features

- **Authentication & Session Handling:** Local credential verification against the `users` table, active-account enforcement, "Remember Me" credential persistence via `SharedPreferences`, and automatic current-user session cleanup on application exit (`AppLifecycleManager`).
- **People Management:** Full CRUD for person records, country nationality lookup (193 seeded countries), debounced unique `national_no` validation, filtering by Person ID / National No / First Name, profile image selection, and reusable `PersonSelector` / `PersonDetailsScreen` modules.
- **User Management:** Manage system users linked 1:1 to people (`person_id` unique constraint), toggle active status, filter by User ID / Person ID / Username / Active Status, view user details, and change passwords.
- **Application & Test Configuration:** View and update fee/metadata for the 7 seeded `application_types` and 3 seeded `test_types`.
- **Local Driving License Applications:** Create, edit, cancel, delete, filter, and inspect local driving license applications across 7 `license_classes`, with context-menu permissions dynamically computed from application status, passed test count, and existing licenses.
- **Test Scheduling, Retakes & Evaluation:** Enforce sequential testing (Vision -> Written -> Practical Street), prevent duplicate active appointments (`CanPrescheduleTestUseCase`), automatically create linked Retake Test applications (Type `7`) when retaking failed tests, and lock appointments upon recording Pass/Fail test results.
- **License Issuance & Lifecycle Services:**
  - **First License Issuance:** Transactional driver creation (if not already a driver), license creation, and application completion.
  - **License Renewal:** Validates active & expired status before issuing a renewed license and deactivating the old one.
  - **Lost / Damaged Replacement:** Issues a replacement license preserving the original class and expiration date while deactivating the previous license.
  - **International Licenses:** Validates Class 3 eligibility and ensures no active international license already exists before issuing a 1-year international license.
  - **Detain & Release Licenses:** Detain active licenses with fine fees, list detained/released records, and release detained licenses via transactional release applications.
- **Drivers Directory & License History:** Browse drivers with active license counts (`Drivers_View`) and inspect a person's complete local and international license history.

---

## Screenshots and UI Preview

> **Note:** Application UI screenshots are not yet included in this repository (`docs/screenshots/` does not currently contain image captures).

Existing image assets in [`assets/`](assets/) are branding, wallpaper, and flavor icons (`assets/image/IconLogo.png`, `assets/image/LogoFinal.jpg`, `assets/image/wallpaper.jpg`, `assets/image/WallPaper2.jpg`, `assets/image/Cars48.png`, `assets/image/staging.png`, `assets/image/production.png`, `assets/staging/staging.svg`, `assets/production/production.svg`).

Recommended screenshots to add under `docs/screenshots/`:

1. Login screen (`LoginScreen`)
2. Dashboard shell with the floating Applications navigation panel (`DashboardScreen`)
3. People management grid and Add/Update Person form
4. Local Driving License Applications list with context menu actions
5. Test Appointments scheduling and Take Test evaluation screens
6. Local & International License details and License History view

---

## Technologies and Dependencies

Direct dependencies verified against [`pubspec.yaml`](pubspec.yaml) and actual imports in [`lib/`](lib/) and [`test/`](test/):

| Package                                             | Version Constraint            | Category               | Actual Usage                                                                     |
| --------------------------------------------------- | ----------------------------- | ---------------------- | -------------------------------------------------------------------------------- |
| `flutter`                                           | SDK (`dart: ^3.11.4`)         | Framework              | Core UI and application runtime                                                  |
| `material_ui`                                       | `^1.12.0`                     | UI Components          | Primary UI widget library imported across screens and core widgets               |
| `flutter_bloc` / `bloc`                             | `^9.1.1` / `any`              | State Management       | `Cubit`, `BlocProvider`, `BlocBuilder`, `BlocObserver` (`SimpleBlocObserver`)    |
| `dartz`                                             | `^0.10.1`                     | Functional Programming | `Either<Failure, T>` return types across repositories and use cases              |
| `equatable`                                         | `^2.1.0`                      | Value Equality         | Immutable entities, `Failure` classes, and Cubit states                          |
| `get_it`                                            | `^9.2.1`                      | Dependency Injection   | Global service locator (`getIt`) in `dependency_injection.dart`                  |
| `go_router`                                         | `^17.3.0`                     | Navigation             | `GoRouter`, `StatefulShellRoute.indexedStack`, query-parameter & `extra` routing |
| `sqflite` / `sqflite_common_ffi` / `sqflite_common` | `2.4.2+1` / `2.4.0+3` / `any` | Local Database         | SQLite persistence and desktop FFI initialization on Windows/Linux/macOS         |
| `shared_preferences`                                | `^2.5.5`                      | Local Storage          | `SharedPrefHelper` for `REMEMBER_ME` and `CURRENT_USER` session persistence      |
| `formz`                                             | `^0.8.0`                      | Form Validation        | `FormzInput` validators (e.g., `UpdateTestTypesScreenCubit` inputs)              |
| `syncfusion_flutter_datagrid`                       | `^35.2.15`                    | Data Grid UI           | Interactive tables for People, Users, Drivers, Applications, Licenses, Tests     |
| `flutter_context_menu`                              | `^0.4.2`                      | Desktop Context Menu   | Row-level action context menus on data grids                                     |
| `image_picker`                                      | `^1.2.3`                      | Media / Files          | Selecting person profile images in `AddUpdatePeopleScreen`                       |
| `uuid`                                              | `^4.6.0`                      | Utilities              | UUID v4 filenames when copying person images in `ClsUtility`                     |
| `path`                                              | `any`                         | Utilities              | Cross-platform path joining (`AppDatabase`, `ClsUtility`)                        |
| `intl`                                              | `any`                         | Date Formatting        | Date formatting helpers                                                          |
| `window_manager`                                    | `^0.7.2`                      | Desktop Windowing      | Sets the native Windows window title per flavor in `bootstrapApp()`              |
| `cupertino_icons`                                   | `^1.0.8`                      | Icons                  | Cupertino icon assets                                                            |
| `mocktail`                                          | `^1.0.5`                      | Testing & Mocking      | Unit, Cubit, and widget flow test mocks (declared in `dependencies`)             |
| `bloc_test`                                         | `^10.0.2`                     | Testing                | `blocTest` assertions for Cubits (declared in `dependencies`)                    |
| `flutter_lints`                                     | `^6.0.0`                      | Static Analysis        | Lint ruleset extended by `analysis_options.yaml` (`dev_dependencies`)            |

> **Unused Declared Dependencies:** `awesome_dialog` (`^3.3.0`) and `path_provider` (`^2.1.6`) are listed in `pubspec.yaml` `dependencies` but are not currently imported anywhere in `lib/`. Dialogs are implemented with Material `AlertDialog` in [`AppDialogs`](lib/core/helpers/app_dialogs.dart).

---

## Architecture Overview

DVLD implements **feature-first Clean Architecture** across `lib/features/` with shared infrastructure in `lib/core/`.

- **Domain Layer:** Immutable `Equatable` entities, typed ID value objects (`lib/core/domain/value_objects/app_ids.dart`), abstract repository contracts returning `Future<Either<Failure, T>>`, and single-responsibility use cases (`BaseUseCase` / `BaseUseCaseNoParams`).
- **Data Layer:** `AppTable` schema/seed classes, local SQLite data sources guarded by `DatabaseErrorMapper.map(...)`, models converting SQLite maps to domain entities, and repository implementations guarded by `RepositoryGuard.run(...)`.
- **Presentation Layer (`ui/` / `presentation/`):** `Cubit` state management (enforced by `prefer_cubit` in `analysis_options.yaml`) using either single-state + status-enum patterns or state subclass hierarchies, paired with `FormFieldState<T>` or `formz` validation.
- **Dependency Injection:** `setupGetIt()` registers `AppDatabase` as a singleton, `SharedPrefHelper` + data sources + repositories + use cases as lazy singletons, and all Cubits as factories.
- **Navigation:** `AppRouter` configures `GoRouter` with `LoginScreen` at `/` and a 5-branch `StatefulShellRoute.indexedStack` in `DashboardScreen`.

For full layer analysis, state patterns, DI registrations, and navigation details, see:

- [`docs/architecture/architecture-overview.md`](docs/architecture/architecture-overview.md)
- [`docs/architecture/dependency-injection.md`](docs/architecture/dependency-injection.md)

---

## Architectural Diagrams

### Clean Architecture Data Flow

```mermaid
flowchart LR
    UI["Presentation (Screen / Widget)"] -->|"User Event"| Cubit["Cubit (flutter_bloc)"]
    Cubit -->|"Calls"| UC["Use Case"]
    UC -->|"Either<Failure, T>"| Repo["Repository Interface"]
    Repo -->|"Implemented by"| RepoImpl["Repository Impl (RepositoryGuard.run)"]
    RepoImpl -->|"Calls"| DS["Local Data Source (DatabaseErrorMapper)"]
    DS -->|"SQL / Transaction"| DB[("AppDatabase (SQLite / FFI)")]
```

### Navigation Shell Structure

```mermaid
flowchart TD
    Root["GoRouter (initialLocation: '/')"] --> Login["'/' -> LoginScreen"]
    Root --> Shell["StatefulShellRoute.indexedStack -> DashboardScreen"]
    Shell --> B0["Branch 0: '/dashboard' (Placeholder canvas)"]
    Shell --> B1["Branch 1: '/applications' (+ Floating Sub-Menu)"]
    Shell --> B2["Branch 2: '/peopleScreen' (+ Add/Update, Details)"]
    Shell --> B3["Branch 3: '/driversScreen'"]
    Shell --> B4["Branch 4: '/manageUsersScreen' (+ Add/Update, Details, Change Password)"]
    B1 --> Sub["Sub-Routes: Local Apps, Tests, Issue/Renew/Replace, International, Detain/Release, App Types, Test Types"]
```

---

## Project Structure

```text
apps/dvld/
├── assets/
│   ├── image/                         # App logos, icons, and wallpapers
│   ├── production/                    # Production flavor SVG asset
│   └── staging/                       # Staging flavor SVG asset
├── docs/
│   ├── architecture/
│   │   ├── application-workflows.md   # Verified workflow Mermaid diagrams
│   │   ├── architecture-overview.md   # Clean Architecture, state, error & routing analysis
│   │   └── dependency-injection.md    # GetIt registration order & lifetimes
│   └── database/
│       └── database-schema.md         # Complete SQLite tables, views & ER diagram
├── lib/
│   ├── core/
│   │   ├── base_use_case/             # BaseUseCase & BaseUseCaseNoParams
│   │   ├── config/                    # AppConfig & bootstrapApp()
│   │   ├── database/                  # AppDatabase singleton & AppTable interface
│   │   ├── di/                        # setupGetIt() service locator & table registration
│   │   ├── domain/value_objects/      # Typed ID wrappers (app_ids.dart)
│   │   ├── error/                     # DataException, Failure hierarchy, DatabaseErrorMapper, RepositoryGuard
│   │   ├── helpers/                   # Constants, SharedPrefHelper, ClsUtility, AppDialogs, forms, extensions
│   │   ├── mapper_to_entity/          # DataMapper<T> interface
│   │   ├── routing/                   # GoRouter configuration (AppRouter, DRoutes)
│   │   ├── theming/                   # Light/dark ThemeData, AppColors, AppSemanticColors, AppTextStyles
│   │   ├── widgets/                   # AppLifecycleManager, PersonAvatar, InfoCardWidget, buttons/fields
│   │   └── simple_bloc_observer.dart  # Global BlocObserver logging
│   ├── features/
│   │   ├── applications/
│   │   │   ├── application_types/     # Manage 7 application types & fees
│   │   │   ├── applications_core/     # Shared applications CRUD & status management
│   │   │   ├── driving_license_services/
│   │   │   │   ├── new_driving_license/local_license/  # Local apps, license classes, issue first license
│   │   │   │   └── renew_license_app/ # Expired license renewal workflow
│   │   │   ├── release_detained_license/ # Release detained license & fee application
│   │   │   └── replace_license/       # Lost or damaged license replacement
│   │   ├── dashboard/                 # DashboardScreen shell with NavigationRail & floating Applications panel
│   │   ├── drivers/                   # Drivers directory & Drivers_View queries
│   │   ├── licenses/
│   │   │   ├── detain_licenses/       # Detain licenses & detained licenses grid
│   │   │   ├── international_license/ # Issue & manage international driving licenses
│   │   │   └── licenses_core/         # Shared local license details, filters & person license history
│   │   ├── login/                     # Authentication & Remember Me persistence
│   │   ├── manage_users/              # Users CRUD, search filters, details & password updates
│   │   ├── people/                    # People CRUD, countries lookup, PersonSelector & details
│   │   └── tests/
│   │       ├── schedule_test/         # First-time, update & retake test appointment scheduling
│   │       ├── take_test/             # Test evaluation & appointment locking
│   │       ├── test_appointments/     # Appointments list & retake transaction support
│   │       ├── test_types/            # Manage Vision, Written & Street test types & fees
│   │       └── tests_core/            # Shared test queries, trial counts & pass checks
│   ├── learing_widgets_and_practice/  # Practice custom text form field snippet
│   ├── dvld_app.dart                  # Root MaterialApp.router widget (ThemeMode.dark default)
│   ├── main.dart                      # Default entry point
│   ├── main_development.dart          # Staging flavor entry point
│   └── main_production.dart           # Production flavor entry point
├── test/                              # 185 test files mirroring lib/features/
├── android/, ios/, linux/, macos/, web/, windows/
├── analysis_options.yaml
└── pubspec.yaml
```

---

## Feature Documentation

### Feature Overview

| Module                                                               | Status                  | Primary Screens                                                                                                                                                         | State Management                                                                                                                                             |
| -------------------------------------------------------------------- | ----------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Authentication (`login`)**                                         | Implemented             | `LoginScreen`                                                                                                                                                           | `LoginScreenCubit`                                                                                                                                           |
| **Dashboard Shell (`dashboard`)**                                    | Partially Implemented\* | `DashboardScreen`                                                                                                                                                       | Stateful widget (`_DashboardScreenState`)                                                                                                                    |
| **People (`people`)**                                                | Implemented             | `PeopleScreen`, `AddUpdatePeopleScreen`, `PersonDetailsScreen`                                                                                                          | `GetAllPeopleCubit`, `AddUpdateFormCubit`, `PersonDetailsCubit`, `PersonSelectorCubit`                                                                       |
| **Users (`manage_users`)**                                           | Implemented             | `ManageUsersScreen`, `AddUpdateUsersScreen`, `ShowDetailsUserScreen`, `ChangePasswordUserScreen`                                                                        | `ManageUsersCubit`, `AddUpdateUserFormCubit`, `UserInformationCardCubit`, `ChangePasswordUserCubit`                                                          |
| **Application Types (`application_types`)**                          | Implemented             | `ApplicationTypesScreen`, `UpdateApplicationTypesScreen`                                                                                                                | `ApplicationTypesScreenCubit`, `UpdateApplicationTypesScreenCubit`                                                                                           |
| **Test Types (`test_types`)**                                        | Implemented             | `TestTypesScreen`, `UpdateTestTypesScreen`                                                                                                                              | `TestTypesScreenCubit`, `UpdateTestTypesScreenCubit`                                                                                                         |
| **Local License Apps (`local_license`)**                             | Implemented             | `ListLocalDrivingLicenseApplicationsScreen`, `AddUpdateLocalDrivingLicenseApplicationScreen`, `ShowLocalDrivingLicenseApplicationInfoScreen`, `IssueFirstLicenseScreen` | `LocalDrivingLicenseApplicationsListScreenCubit`, `AddUpdateLocalDrLiApplicationScreenCubit`, `DrivingLicenseApplicationInfoCubit`, `IssueFirstLicenseCubit` |
| **Test Scheduling & Taking (`tests`)**                               | Implemented             | `TestAppointmentsListScreen`, `ScheduleTestWidgetScreen`, `TakeTestScreen`                                                                                              | `TestAppointmentsListCubit`, `ScheduleTestCubit`, `TakeTestCubit`                                                                                            |
| **Drivers (`drivers`)**                                              | Implemented             | `DriversScreen`                                                                                                                                                         | `DriversScreenCubit`                                                                                                                                         |
| **Licenses Core & History (`licenses_core`)**                        | Implemented             | `ShowLicenseInfoScreen`, `PersonLicenseHistoryScreen`                                                                                                                   | `ShowLicenseInfoCubit`, `DriverLicenseInfoWithFilterCubit`, `DriverLicensesHistoryControlCubit`, `PersonLicenseHistoryScreenCubit`                           |
| **International Licenses (`international_license`)**                 | Implemented             | `InternationalLicenseListScreen`, `NewInternationalLicenseScreen`, `ShowInternationalLicenseInfoScreen`                                                                 | `InternationalLicenseListCubit`, `NewInternationalLicenseCubit`, `ShowInternationalLicenseInfoCubit`                                                         |
| **Renew License (`renew_license_app`)**                              | Implemented             | `RenewLicenseAppScreen`                                                                                                                                                 | `RenewLicenseAppCubit`                                                                                                                                       |
| **Replace License (`replace_license`)**                              | Implemented             | `ReplaceLicenseScreen`                                                                                                                                                  | `ReplaceLicenseCubit`                                                                                                                                        |
| **Detain & Release (`detain_licenses`, `release_detained_license`)** | Implemented             | `DetainLicenseListScreen`, `DetainLicenseScreen`, `ReleaseDetainedLicenseScreen`                                                                                        | `DetainedLicensesListCubit`, `DetainLicenseCubit`, `ReleaseDetainedLicenseCubit`                                                                             |

_\*Dashboard note: The `NavigationRail`, floating Applications sub-menu, and route shell work as expected, while the top AppBar action icons (`Settings`, `Notifications`, `Profile`) currently have empty `onPressed: () {}` handlers and the root `/dashboard` and `/applications` branches render empty placeholder `Text('')` widgets over the wallpaper._

### Core Module Summaries

- **Authentication (`login`):** Queries `users` via `LoginLocalDataSource.login`, checks `isActive`, stores/clears `REMEMBER_ME` and `CURRENT_USER` in `SharedPreferences` via `LoginRepositoryImpl`, and relies on `AppLifecycleManager` to clear `CURRENT_USER` on app exit (`onDetach`).
- **People (`people`):** Manages `PeopleEntity` and `CountryEntity` records through `PeopleRepos` / `PeopleReposImp` / `PeopleLocalDataSource`. Enforces unique `national_no` asynchronously (600 ms debounce) in `AddUpdateFormCubit` and copies selected images via `ClsUtility`.
- **Users (`manage_users`):** Manages `UserEntity` accounts linked to `people`. Prevents duplicate user accounts per person (`IsUserExistForPersonIdUseCase`) and supports debounced multi-criteria search in `ManageUsersCubit`.
- **Local Driving License Applications (`local_license`):** Computes row context-menu permissions in `GetLocalApplicationMenuPermissionsUseCase` based on `ApplicationStatus.newApp`, `passedTestCount` (0–3), and `IsLicenseExistUseCase`. `IssueFirstLicenseDataSourceImpl` atomically creates a `Drivers` record (if absent), inserts a `licenses` row (`issue_reason = 1`), and marks the parent `applications` row as `3` (Completed).
- **Tests (`test_types`, `tests_core`, `test_appointments`, `schedule_test`, `take_test`):** `CanPrescheduleTestUseCase` blocks scheduling if an active unlocked appointment exists or the test type was already passed. `SaveScheduleTestAppointmentUseCase` handles first-time scheduling, rescheduling, and atomic retake creation (`CreateScheduleAndRetakeTestApplicationUseCase`). `TestLocalDataSourceImpl.addNewTest` records the test result and locks the appointment (`IsLocked = 1`) in a single transaction.
- **License Services (`renew_license_app`, `replace_license`, `international_license`, `detain_licenses`, `release_detained_license`):** Each service validates eligibility rules inside a SQLite transaction, creates a completed `applications` record for the corresponding `EnumApplicationTypes` ID, and updates or issues the license/detain record atomically.

---

## Database Documentation

DVLD uses local **SQLite** (`dvld_database.db`, version `1`) with `PRAGMA foreign_keys = ON` enforced in `AppDatabase`.

### Database Tables & Views

| Table / View                              | Type  | Primary Key                            | Key Relationships                                                                                    |
| ----------------------------------------- | ----- | -------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `countries`                               | Table | `country_id`                           | Referenced by `people.nationality_country_id`                                                        |
| `people`                                  | Table | `person_id`                            | FK to `countries`; referenced by `users`, `applications`, `Drivers`                                  |
| `users`                                   | Table | `user_id`                              | Unique FK to `people`; referenced as creator/releaser across transactional tables                    |
| `application_types`                       | Table | `application_type_id`                  | Referenced by `applications.application_type_id`                                                     |
| `test_types`                              | Table | `test_type_id`                         | Referenced by `TestAppointments.TestTypeID`                                                          |
| `license_classes`                         | Table | `license_class_id`                     | Referenced by `local_driving_license_applications`, `licenses`                                       |
| `applications`                            | Table | `application_id`                       | FKs to `people`, `application_types`, `users`                                                        |
| `local_driving_license_applications`      | Table | `local_driving_license_application_id` | FKs to `applications`, `license_classes`                                                             |
| `TestAppointments`                        | Table | `TestAppointmentID`                    | FKs to `test_types`, `local_driving_license_applications`, `users`, `applications` (nullable retake) |
| `tests`                                   | Table | `test_id`                              | FKs to `TestAppointments`, `users`                                                                   |
| `Drivers`                                 | Table | `DriverID`                             | FKs to `people`, `users`                                                                             |
| `licenses`                                | Table | `license_id`                           | FKs to `applications`, `Drivers`, `license_classes`, `users`                                         |
| `InternationalLicenses`                   | Table | `InternationalLicenseID`               | FKs to `applications`, `Drivers`, `licenses`, `users`                                                |
| `DetainedLicenses`                        | Table | `DetainID`                             | FKs to `licenses`, `users` (creator & optional releaser), `applications` (optional release)          |
| `local_driving_license_applications_view` | View  | —                                      | Joins local apps, applications, license classes, people, and passed test count                       |
| `Drivers_View`                            | View  | —                                      | Joins drivers, people, and active license count                                                      |
| `TestAppointments_View`                   | View  | —                                      | Joins appointments, test types, local apps, applications, people, license classes                    |
| `DetainedLicenses_View`                   | View  | —                                      | Joins detained licenses, licenses, drivers, and people                                               |

### Entity Relationship Summary

```mermaid
erDiagram
    countries ||--o{ people : "nationality_country_id"
    people ||--o| users : "person_id"
    people ||--o{ applications : "applicant_person_id"
    people ||--o{ Drivers : "PersonID"
    application_types ||--o{ applications : "application_type_id"
    applications ||--o{ local_driving_license_applications : "application_id"
    license_classes ||--o{ local_driving_license_applications : "license_class_id"
    local_driving_license_applications ||--o{ TestAppointments : "LocalDrivingLicenseApplicationID"
    test_types ||--o{ TestAppointments : "TestTypeID"
    TestAppointments ||--o{ tests : "test_appointment_id"
    Drivers ||--o{ licenses : "driver_id"
    applications ||--o{ licenses : "application_id"
    licenses ||--o{ InternationalLicenses : "IssuedUsingLocalLicenseID"
    licenses ||--o{ DetainedLicenses : "LicenseID"
```

For full column definitions, seed counts, SQL view projections, and desktop FFI initialization details, see [`docs/database/database-schema.md`](docs/database/database-schema.md).

---

## Application Workflows

### Local Driving License & Sequential Testing Workflow

```mermaid
flowchart TD
    Start["Create Local License App<br/>(Status: 1 New)"] --> Check{"passed_test_count"}
    Check -->|"0"| T1["Schedule Vision Test (Type 1)"]
    Check -->|"1"| T2["Schedule Written Test (Type 2)"]
    Check -->|"2"| T3["Schedule Practical Test (Type 3)"]
    T1 & T2 & T3 --> Guard["CanPrescheduleTestUseCase<br/>(No active appointment & not passed)"]
    Guard --> Save["SaveScheduleTestAppointmentUseCase<br/>(Creates Retake App Type 7 if retaking)"]
    Save --> Eval["TakeTestCubit.saveTakeTest()<br/>(Insert tests row + IsLocked = 1)"]
    Eval --> Check
    Check -->|"3 & No License"| Issue["IssueFirstLicenseDataSourceImpl<br/>(Create Driver if needed + Insert License + Complete App)"]
```

For detailed sequence and transaction diagrams covering Authentication, License Renewal, License Replacement, International License Issuance, and Detainment/Release, see [`docs/architecture/application-workflows.md`](docs/architecture/application-workflows.md).

---

## Prerequisites

- **Dart SDK:** `^3.11.4` (configured in `pubspec.yaml`; verified locally with Flutter `3.50.1` / Dart `3.14.0`).
- **Flutter SDK:** Stable channel compatible with Dart `^3.11.4`.
- **IDE:** VS Code (with Dart/Flutter extensions; `.vscode/launch.json` is preconfigured) or Android Studio.
- **Platform Tooling:**
  - **Windows (Primary verified desktop target):** Visual Studio with "Desktop development with C++" workload (CMake + MSVC) for `sqflite_common_ffi` and `window_manager`.
  - **Linux / macOS:** Standard Flutter desktop prerequisites (GTK 3 / CMake / Ninja on Linux; Xcode on macOS).
  - **Android / iOS:** Android SDK / Xcode if targeting mobile builds (see [Platform Caveats](#known-issues-and-limitations)).

---

## Installation and Setup

1. **Clone the monorepo and navigate to the DVLD app directory:**

   ```bash
   git clone https://github.com/engIbrahemQruea/flutter-portfolio-lab.git
   cd flutter-portfolio-lab/apps/dvld
   ```

2. **Install Flutter dependencies:**

   ```bash
   flutter pub get
   ```

3. **Database setup:**
   No manual database setup is required. On first launch, `AppDatabase` automatically creates `dvld_database.db` (via `sqflite_common_ffi` on desktop or `sqflite` on mobile), executes all `CREATE TABLE` / `CREATE VIEW` statements, and seeds initial reference and sample records (countries, people, users, application types, test types, license classes, applications, appointments, tests, drivers, and licenses).

---

## Environment Configuration

DVLD does **not** use `.env` files or external backend services at runtime.

- **Flavor Entry Points:**
  - [`lib/main.dart`](lib/main.dart) — Default entry point without `AppConfig` flavor setup.
  - [`lib/main_development.dart`](lib/main_development.dart) — Staging flavor (`appName: 'DVLD Staging'`).
  - [`lib/main_production.dart`](lib/main_production.dart) — Production flavor (`appName: 'DVLD'`).
- **Flavor Constants (`FlavorConstants` in [`lib/core/helpers/constance.dart`](lib/core/helpers/constance.dart)):** Defines `appNameStaging`, `appNameProduction`, and placeholder `apiUrlStaging` / `apiUrlProduction` strings passed into `AppConfig` inside `bootstrapApp()`. All current persistence is local SQLite + `SharedPreferences`; no HTTP requests are executed.
- **Assets Flavors (`pubspec.yaml`):** `default-flavor: staging`, with flavor-scoped asset directories `assets/staging/` and `assets/production/`.
- **VS Code Launch Configurations:** [`.vscode/launch.json`](.vscode/launch.json) defines `dvld (Staging - Debug)`, `dvld ( Production - Debug)`, `dvld (Staging - Release)`, and `dvld (Production - Release)`.
- **Seeded Login Accounts:** Sample user accounts exist in [`UserTable`](lib/features/manage_users/data/datasources/user_table.dart) (`user_name` values include active accounts `Msaqer77` and `user4`, and inactive account `Omar1`) for local development testing.

---

## Running the Application

Run on Windows desktop (recommended primary target):

```bash
# Default entry point
flutter run -d windows

# Staging flavor
flutter run -d windows --flavor staging -t lib/main_development.dart

# Production flavor
flutter run -d windows --flavor production -t lib/main_production.dart
```

For other desktop or mobile devices attached via `flutter devices`:

```bash
flutter run -d <device-id>
```

---

## Testing

The repository contains **185 test files** under [`test/`](test/) mirroring `lib/features/`, using `flutter_test`, `mocktail`, and `bloc_test` (no separate `integration_test/` directory exists).

### Test Suite Breakdown

| Layer / Type                                            | Test File Count | Scope                                                                                                                           |
| ------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| **Domain Unit Tests** (`domain/`)                       | 116             | Entities, parameter objects, and use cases                                                                                      |
| **Data Unit Tests** (`data/`)                           | 20              | Models (`fromMap`/`toMap`) and repository implementations (`RepositoryGuard`)                                                   |
| **Cubit Tests** (`ui/**/logic/`, `presentation/logic/`) | 18              | State transitions, debounced filtering, form validation via `bloc_test`                                                         |
| **Screen/Widget Flow Tests** (`integration/`)           | 27              | `testWidgets` screen flows wired with `getIt`, `GoRouter`, and `mocktail` mocks                                                 |
| **Component Widget Tests** (`ui/screen/`)               | 4               | Focused UI widget tests (`replace_license` screens and widgets)                                                                 |
| **Total**                                               | **185**         | **All features (`applications`: 50, `tests`: 49, `licenses`: 44, `people`: 16, `manage_users`: 15, `drivers`: 10, `login`: 1)** |

### Running Tests

```bash
# Run the full test suite
flutter test

# Run tests for a specific feature or file
flutter test test/features/login/integration/login_screen_flow_test.dart
flutter test test/features/people/
```

**Verified Test Execution Results (2026-12-19):**

- **Targeted Flow Run (`flutter test test/features/login/integration/login_screen_flow_test.dart`):** `14` passed, `0` failed (`All tests passed!`).
- **Full Suite Run (`flutter test`):** Observed `1358` passed and `1` failed (`test/features/applications/replace_license/integration/replace_license_flow_test.dart` — `FlutterError.onError` assertion `_pendingExceptionDetails != null`) across `140` reporting test files before the runner stalled after `update_test_types_screen_flow_test.dart` and was cancelled manually.

---

## Code Quality and Standards

Linting and Cubit conventions are configured in [`analysis_options.yaml`](analysis_options.yaml):

- Extends `package:flutter_lints/flutter.yaml`.
- Enables `bloc` rules: `prefer_cubit`, `prefer_file_naming_conventions`, `prefer_void_public_cubit_methods`.
- Excludes generated/platform directories (`build/**`, `android/**`, `ios/**`, `web/**`, `windows/**`, `macos/**`, `linux/**`).

Useful quality commands:

```bash
# Format Dart code
dart format .

# Run static analysis
flutter analyze
```

**Verified `flutter analyze` Result (2026-12-19):**

- `155 issues found` (`0` errors, `82` warnings, `73` info diagnostics — primarily dead null-aware expressions, deprecated `window` test bindings, unused imports/variables, and `avoid_types_as_parameter_names`).

---

## Build and Release

Platform directories present in the repository: `windows/`, `linux/`, `macos/`, `android/`, `ios/`, `web/`.

### Supported / Verified Targets

- **Windows Desktop (Primary):**

  ```bash
  flutter build windows --release -t lib/main_production.dart
  ```

- **Linux / macOS Desktop:** Configured with standard Flutter CMake/Xcode runners (`sqflite_common_ffi` initialized for `Platform.isLinux || Platform.isMacOS`), though `setWindowsTitle` only executes on Windows and image backup uses a Windows path (see limitations).

  ```bash
  flutter build linux --release -t lib/main_production.dart
  flutter build macos --release -t lib/main_production.dart
  ```

- **Android / iOS:** Platform directories exist in the repository (`sqflite` supports mobile natively); release builds require platform signing configuration not stored in the repository.
- **Web (`web/`):** **Not currently supported** at runtime because `lib/main.dart`, `lib/core/config/app_bootstrap.dart`, `lib/core/helpers/cls_utility.dart`, and Cubits import `dart:io` and `sqflite_common_ffi` directly.

---

## Contributing

1. Follow the existing feature-first Clean Architecture structure (`data/`, `domain/`, `ui/` or `presentation/`).
2. Use `Cubit` (`flutter_bloc`), `Either<Failure, T>` (`dartz`), `Equatable`, and `getIt` dependency registration.
3. Mirror `lib/` directory structure in `test/` with `<file_name>_test.dart` naming and Arrange–Act–Assert structure using `mocktail` and `bloc_test`.
4. Run `dart format .`, `flutter analyze`, and `flutter test` before opening a pull request.

---

## Known Issues and Limitations

- **Hardcoded Windows Image Backup Path:** [`lib/core/helpers/constance.dart`](lib/core/helpers/constance.dart) defines `destinationFolder = r'D:\Backups\DVLD-People-Images\'`, and [`ClsUtility`](lib/core/helpers/cls_utility.dart) copies person photos directly to this `D:\` path. Non-Windows platforms or machines without a writable `D:\` drive will fail to persist copied profile images.
- **Database Schema Upgrades Unimplemented:** `AppDatabase` is at version `1`, and every `AppTable.onUpgrade` implementation throws `UnimplementedError()`.
- **Plaintext Passwords in Local Seed/Storage:** `UserTable` and `LoginLocalDataSource` compare and store passwords as plain text in local SQLite (`users.password`) and `SharedPreferences`.
- **Placeholder UI Elements:** In `DashboardScreen`, the top `AppBar` actions (`Settings`, `Notifications`, `Profile`) have empty `onPressed: () {}` callbacks, and the root `/dashboard` and `/applications` shell tabs render empty `Text('')` placeholders over the wallpaper.
- **Unbundled Font Family & Missing Asset Folder:** `AppTextStyles.fontFamily` is set to `'Cairo'`, while `pubspec.yaml` declares no `fonts:` section; `pubspec.yaml` also references `assets/common/`, which does not exist on disk.
- **Unused Dependencies & Misplaced Dev Packages:** `awesome_dialog` and `path_provider` are unused in `lib/`; `mocktail` and `bloc_test` are listed under `dependencies:` instead of `dev_dependencies:`.
- **Web Incompatibility:** Direct `dart:io` imports across 8 files and `sqflite_common_ffi` usage prevent Flutter Web execution.
- **Static Analysis & Deep Windows Paths:** `flutter analyze` currently exits with `155` warnings/info diagnostics (`0` errors). Additionally, several nested file paths under `lib/features/applications/driving_license_services/new_driving_license/local_license/` exceed 260 characters on Windows if long-path support is disabled.
- **Full Test Suite Hang / Existing Failure:** Running the entire `flutter test` suite hit 1 assertion failure in `replace_license_flow_test.dart` (`FlutterError.onError` restoration) and stalled after `1358` passing tests (`140` files reported), requiring manual cancellation.

---

## Roadmap

- Replace the hardcoded `D:\Backups\DVLD-People-Images\` path with `path_provider` application support directories.
- Hash user passwords instead of storing plaintext credentials in SQLite and `SharedPreferences`.
- Implement `DashboardScreen` analytics/summary content and wire up the AppBar `Settings`, `Notifications`, and `Profile` actions.
- Add `GoRouter` authentication redirects to protect shell routes.
- Bundle the `Cairo` font assets in `pubspec.yaml` (or update `AppTextStyles.fontFamily`), remove unused packages (`awesome_dialog`), and move `mocktail`/`bloc_test` to `dev_dependencies`.
- Resolve the 155 static analysis warnings/infos and implement `AppTable.onUpgrade` migrations for future schema versions.
- Capture and add UI screenshots to `docs/screenshots/`.

---

## License

This application resides inside the `flutter-portfolio-lab` repository, which is licensed under the **MIT License** — see [`../../LICENSE`](../../LICENSE) (Copyright (c) 2026 Ibrahim Qurea). Note that `apps/dvld/` does not contain a separate standalone `LICENSE` file, and [`pubspec.yaml`](pubspec.yaml) specifies `publish_to: "none"` to prevent accidental publishing to pub.dev.

---

## Author and Contact

- **Author:** Ibrahim Qurea
- **GitHub:** [@engIbrahemQruea](https://github.com/engIbrahemQruea)
- **LinkedIn:** [Ibrahem Qruea](https://www.linkedin.com/in/ibrahem-qureai-ba901138a)
- **Repository:** [flutter-portfolio-lab](https://github.com/engIbrahemQruea/flutter-portfolio-lab)
