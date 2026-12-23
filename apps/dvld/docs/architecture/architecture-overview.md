# DVLD Architecture Overview

DVLD is structured around **Clean Architecture** organized by feature (`lib/features/<feature>/`), backed by shared infrastructure in `lib/core/`.

---

## 1. Architectural Layers

### 1.1 Domain Layer
- **Entities & Read Entities:** Immutable Dart classes extending `Equatable` (e.g., `PeopleEntity`, `UserEntity`, `ApplicationEntity`, `LicenseEntity`, `LicenseDetailsEntity`, `ScheduleTestInfoEntity`). Typed IDs (`TestTypeId`, `LocalLicenseAppId`, `UserId`, `RetakeTestApplicationId`) live in [`lib/core/domain/value_objects/app_ids.dart`](../../lib/core/domain/value_objects/app_ids.dart).
- **Repository Contracts:** Abstract classes defining `Future<Either<Failure, T>>` contracts (e.g., `PeopleRepos`, `UserRepository`, `ApplicationsRepository`, `LicenseRepository`, `TestAppointmentsRepository`, `DetainLicensesRepository`).
- **Use Cases:** Single-responsibility classes—many extending `BaseUseCase<Type, Params>` or `BaseUseCaseNoParams<Type>` from [`lib/core/base_use_case/base_use_case.dart`](../../lib/core/base_use_case/base_use_case.dart)—orchestrating repository calls and domain rules (e.g., `CanPrescheduleTestUseCase`, `GetLocalApplicationMenuPermissionsUseCase`, `SaveScheduleTestAppointmentUseCase`, `IssueFirstLicenseUseCase`).

> **Layer Observation:** Most domain use cases depend only on repository contracts and `dartz`/`equatable`. A few UI-coupled or helper imports exist in specific features—for example, `AddUpdateLocalDrLiApplicationScreenCubit` and `TakeTestCubit` use `GetDataSharedPrefUseCase`, and `IssueReason` (`lib/features/licenses/licenses_core/domain/entities/issue_reason.dart`) imports `EnumApplicationTypes` for replacement mapping.

### 1.2 Data Layer
- **Table & View Definitions:** Classes implementing `AppTable` (`onCreate`, `onUpgrade`) encapsulate `CREATE TABLE`, `CREATE VIEW`, and seed queries.
- **Data Sources:** Local SQLite data sources query `AppDatabase` (`sqflite` / `sqflite_common_ffi`), wrap operations with `DatabaseErrorMapper.map(...)` to translate `DatabaseException` and missing rows into typed `DataException` subclasses, and execute multi-table operations inside `db.transaction(...)` (e.g., `IssueFirstLicenseDataSourceImpl`, `RenewLicenseDataSource`, `ReplaceLicenseDataSource`, `ReleaseDetainedLicenseDataSource`, `InternationalLicensesLocalDataSource`, `TestLocalDataSourceImpl`, `TestAppointmentLocalDataSourceImpl`).
- **Models:** Data transfer objects with `fromMap`/`fromJson`/`toMap`/`toJson` mapping to SQLite rows and converting to domain entities (some implementing `DataMapper<T>` from [`lib/core/mapper_to_entity/data_mapper.dart`](../../lib/core/mapper_to_entity/data_mapper.dart)).
- **Repository Implementations:** Concrete implementations wrap data source calls in `RepositoryGuard.run(...)` ([`lib/core/error/repository_guard.dart`](../../lib/core/error/repository_guard.dart)) so exceptions become `Left(Failure)` values and results become `Right(T)`.

### 1.3 Presentation Layer (`ui/` or `presentation/`)
- **Screens & Widgets:** Built with `material_ui`, `flutter_bloc`, `syncfusion_flutter_datagrid` for tabular data grids, and `flutter_context_menu` for row context menus.
- **Cubits & States:** State management uses `Cubit` (`flutter_bloc`), tracked globally via `SimpleBlocObserver` ([`lib/core/simple_bloc_observer.dart`](../../lib/core/simple_bloc_observer.dart)). Note that `analysis_options.yaml` enables `prefer_cubit`, `prefer_file_naming_conventions`, and `prefer_void_public_cubit_methods`.
- **State Patterns Observed:** Cubits are not uniform across every module; two distinct `Equatable` state patterns are used:
  - **Single-state + status enum:** Most feature Cubits use a single immutable state class with `copyWith` and a status enum (`LoginStatus`, `EnManageUsersStatus`, `RequestStatus`, `TakeTestStatus`), often combined with a 300–500 ms `Timer` debounce for search filtering (`ManageUsersCubit`, `LocalDrivingLicenseApplicationsListScreenCubit`, `InternationalLicenseListCubit`).
  - **State subclass hierarchy:** Some list/details Cubits emit distinct state subclasses (`Initial`, `Loading`, `Loaded`/`Success`, `Failure`), such as `GetAllPeopleCubit` and `InternationalLicenseListCubit`.
  - **Form validation:** Uses either custom `FormFieldState<T>` ([`lib/core/helpers/forms/form_field_state.dart`](../../lib/core/helpers/forms/form_field_state.dart)) with async debounced uniqueness checks (e.g., `AddUpdateFormCubit` for national numbers) or `formz` inputs (`FormzInput`, e.g., `UpdateTestTypesScreenCubit`).

### 1.4 Core Module (`lib/core/`)
- **Config & Bootstrap:** `AppConfig` and `bootstrapApp()` for `staging` and `production` flavors (`window_manager` title setup on Windows, desktop SQLite FFI initialization).
- **Database:** `AppDatabase` and `AppTable`.
- **DI:** `getIt` container in [`lib/core/di/dependency_injection.dart`](../../lib/core/di/dependency_injection.dart).
- **Error Handling:** `DataException` (`DatabaseQueryException`, `RecordNotFoundException`, `DuplicateRecordException`, `ForeignKeyConstraintException`), `Failure` (`LocalDatabaseFailure`, `LinkedRecordFailure`, `NotFoundFailure`, `DuplicateEntryFailure`, `BusinessRuleFailure`, `CacheFailure`, `ServerFailure` hierarchy, `UnexpectedFailure`), `DatabaseErrorMapper`, and `RepositoryGuard`.
- **Navigation:** `AppRouter` and `DRoutes` (`go_router`).
- **Theming & Shared Widgets:** `AppTheme` (light/dark Material 3 themes with `AppSemanticColors`), `AppDialogs`, `AppLifecycleManager`, `PersonAvatar`, `InfoCardWidget`.

---

## 2. End-to-End Data Flow

```mermaid
flowchart LR
    UI["Screen / Widget"] -->|"User Action"| Cubit["Feature Cubit"]
    Cubit -->|"Calls"| UC["Domain Use Case"]
    UC -->|"Returns Either<Failure, T>"| Repo["Repository Contract"]
    Repo -->|"Implemented by"| RepoImpl["Repository Impl (RepositoryGuard.run)"]
    RepoImpl -->|"Calls & maps DataException -> Failure"| DS["Local Data Source (DatabaseErrorMapper)"]
    DS -->|"Queries / Transactions"| DB[("AppDatabase (SQLite / FFI)")]
    DB -->|"Rows / IDs"| DS
    DS -->|"Models"| RepoImpl
    RepoImpl -->|"Right(Entity) / Left(Failure)"| UC
    UC -->|"fold(failure, success)"| Cubit
    Cubit -->|"emit(newState)"| UI
```

---

## 3. Navigation Architecture (`go_router`)

Routing is configured in [`lib/core/routing/app_router.dart`](../../lib/core/routing/app_router.dart) using route constants from [`lib/core/routing/routes.dart`](../../lib/core/routing/routes.dart):

- **Initial Route:** `DRoutes.loginScreen` (`'/'`) renders `LoginScreen` wrapped in a `BlocProvider` for `LoginScreenCubit`.
- **Authenticated Shell:** `StatefulShellRoute.indexedStack` renders `DashboardScreen` with a `NavigationRail` across 5 shell branches:
  1. `DRoutes.dashboard` (`'/dashboard'`) — currently a blank placeholder canvas over the background wallpaper.
  2. `DRoutes.applications` (`'/applications'`) — hosts nested sub-routes for all license services, test scheduling/taking, application types, and test types, navigated from the floating Applications panel in `DashboardScreen`.
  3. `DRoutes.peopleScreen` (`'/peopleScreen'`) — People list with nested `addUpdatePeopleScreen` and `personDetailsScreen`.
  4. `DRoutes.drivers` (`'/driversScreen'`) — Drivers directory.
  5. `DRoutes.manageUsersScreen` (`'/manageUsersScreen'`) — User management with nested `addUpdateUsersScreen`, `showDetailsUserScreen`, and `changePasswordUserScreen`.
- **Parameters:** IDs are passed via URI query parameters (e.g., `personId`, `userId`, `localDrLiApplicationId`, `licenseId`, `internationalId`, `testAppointmentId`, `appTypeId`, `testTypeId`), while `ScheduleTestType` is passed via `state.extra` to `listTestAppointmentsScreen` and `scheduleTestWidgetScreen`.
- **Route Guards:** No global `GoRouter.redirect` authentication guard is currently configured; login success navigates directly to the shell.
