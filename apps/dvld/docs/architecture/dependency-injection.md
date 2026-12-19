# Dependency Injection (`GetIt`)

All dependencies are registered in [`lib/core/di/dependency_injection.dart`](../../lib/core/di/dependency_injection.dart) via the global `getIt = GetIt.instance` service locator, invoked once at startup by `setupGetIt()`.

---

## 1. Initialization Order

`setupGetIt()` executes in the following order:

1. **Database & Tables (`registerSingleton`):**
   - Instantiates `AppDatabase()`.
   - Calls `_registerDatabaseTables(appDatabase)` to register all 17 `AppTable` table/view definitions in dependency order (`PeopleTable`, `UserTable`, `ApplicationTypeTable`, `TestTypeTable`, `LicenseClassTable`, `ApplicationTable`, `LocalDrivingLicenseApplicationTable`, `TestAppointmentsTable`, `TestTable`, `LocalDrivingLicenseApplicationViewTable`, `DriversTable`, `LicenseTable`, `DriversView`, `InternationalLicensesTable`, `TestAppointmentsViewTable`, `DetainedLicensesTable`, `DetainedLicensesView`).
   - Registers `AppDatabase` as an eager singleton (`registerSingleton<AppDatabase>`).
2. **Local Key-Value Storage (`registerLazySingleton`):**
   - Awaits `SharedPreferences.getInstance()` and registers `SharedPrefHelper`.
3. **Feature Modules:**
   - **Auth & People:** `registerLoginDependencies`, `registerPeopleDependencies`, `registerPeopleFormDependencies`, `registerPersonDetailsDependencies`, `registerPersonSelectorDependencies`.
   - **Users:** `registerUsersDependencies`, `registerUserFormDependencies`, `registerUserDetailsDependencies`, `registerChangePasswordDependencies`.
   - **Applications & Local Licenses:** `registerApplicationsCoreDependencies`, `registerApplicationTypesDependencies`, `registerLocalLicenseApplicationDependencies`, `registerLocalLicenseListDependencies`, `registerLicenseApplicationInfoWidgetDependencies`, `registerIssueFirstLicenseDependencies`, `registerShowLicenseInfoDependencies`, `registerRenewLicenseDependencies`, `registerReplaceLicenseDependencies`.
   - **Tests:** `registerTestTypesDependencies`, `registerTestsCoreDependencies`, `registerTestAppointmentsDependencies`, `registerScheduleTestDependencies`, `registerTakeTestDependencies`.
   - **Drivers, International & Detained Licenses:** `registerDriversDependencies`, `registerLicensesCoreDependencies`, `registerLicenseHistoryControlDependencies`, `registerPersonLicenseHistoryDependencies`, `registerInternationalLicenseDependencies`, `registerNewInternationalLicenseDependencies`, `registerInternationalLicenseInfoDependencies`, `registerInternationalLicenseListDependencies`, `registerDetainLicenseDependencies`, `registerReleaseDetainedLicenseDependencies`, `registerDetainedLicenseListDependencies`.

---

## 2. Registration Lifetimes

| Lifetime | Components Registered | Rationale |
|---|---|---|
| `registerSingleton` | `AppDatabase` | Single shared SQLite connection and table registry initialized at startup. |
| `registerLazySingleton` | `SharedPrefHelper`, all `*LocalDataSource`, all `*Repository`, all domain use cases | Created on first resolution and reused across screens without duplicating data source or repository state. |
| `registerFactory` | All presentation `Cubit` classes (25+ Cubits) | Fresh Cubit instance per route/widget lifecycle, provided via `BlocProvider(create: (_) => getIt<...>())` in `AppRouter`. |

> **Note:** In `AppRouter`, `GetAllPeopleCubit` is instantiated inline using `getIt<GetListPeopleUseCase>()`, `getIt<GetPeopleByIdUseCase>()`, `getIt<GetPeopleByNationalNoUseCase>()`, `getIt<GetPeopleByFirstNameUseCase>()`, and `getIt()` (`DeletePeopleUseCase`), rather than via `getIt<GetAllPeopleCubit>()` (though `GetAllPeopleCubit` is also registered as a factory in `registerPeopleDependencies()`).
