# Application Workflows

The diagrams below trace real execution flows verified in the DVLD source code.

---

## 1. Application Startup & Authentication

Verified in [`lib/core/config/app_bootstrap.dart`](../../lib/core/config/app_bootstrap.dart), [`lib/features/login/presentation/logic/login_screen_cubit/login_screen_cubit.dart`](../../lib/features/login/presentation/logic/login_screen_cubit/login_screen_cubit.dart), and [`lib/features/login/data/datasources/login_local_data_source.dart`](../../lib/features/login/data/datasources/login_local_data_source.dart).

```mermaid
sequenceDiagram
    participant Entry as main_development / main_production
    participant Boot as bootstrapApp()
    participant DI as setupGetIt()
    participant Cubit as LoginScreenCubit
    participant Prefs as SharedPrefHelper
    participant DS as LoginLocalDataSource
    participant DB as AppDatabase (SQLite)

    Entry->>Boot: bootstrapApp(appConfig)
    Boot->>Boot: sqfliteFfiInit() (Windows/Linux/macOS)
    Boot->>Boot: setWindowsTitle(appConfig.appName)
    Boot->>DI: Register AppDatabase, Tables, SharedPrefs, Features
    Boot->>Cubit: Launch DvldApp -> LoginScreen
    Cubit->>Prefs: getObject('REMEMBER_ME')
    Cubit->>DS: login(userName, password)
    DS->>DB: SELECT * FROM users WHERE user_name = ? AND password = ? LIMIT 1
    alt Credentials not found
        DS-->>Cubit: RecordNotFoundException -> NotFoundFailure
    else Account is_active == 0
        Cubit-->>Cubit: Emit LoginStatus.inactiveAccount
    else Active account
        Cubit->>Prefs: Save/Clear 'REMEMBER_ME' & Save 'CURRENT_USER'
        Cubit-->>Cubit: Emit LoginStatus.success -> GoRouter to Dashboard
    end
```

---

## 2. Local Driving License, Sequential Testing & First License Issuance

Verified in [`GetLocalApplicationMenuPermissionsUseCase`](../../lib/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_local_application_menu_permissions_use_case.dart), [`CanPrescheduleTestUseCase`](../../lib/features/tests/test_appointments/domain/use_cases/can_preschedule_test_use_case.dart), [`TestLocalDataSourceImpl`](../../lib/features/tests/tests_core/data/data_sources/test_local_data_source_impl.dart), and [`IssueFirstLicenseDataSourceImpl`](../../lib/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/issue_first_license/issue_first_license_data_source_impl.dart).

```mermaid
flowchart TD
    A["Create Local Driving License Application<br/>(applications status = 1 New + local_driving_license_applications)"] --> B{"passed_test_count"}
    B -->|"0"| C["Schedule Vision Test (Type 1)"]
    B -->|"1"| D["Schedule Written Test (Type 2)"]
    B -->|"2"| E["Schedule Practical Street Test (Type 3)"]
    C --> F["CanPrescheduleTestUseCase:<br/>No active unlocked appointment & not already passed"]
    D --> F
    E --> F
    F --> G["SaveScheduleTestAppointmentUseCase<br/>(First-time: insert TestAppointments;<br/>Retake: transaction creates Retake App Type 7 + TestAppointment)"]
    G --> H["TakeTestCubit.saveTakeTest()<br/>(Insert tests row + lock TestAppointments.IsLocked = 1)"]
    H -->|"Fail (test_result = 0)"| B
    H -->|"Pass (test_result = 1)"| B
    B -->|"3 (All tests passed & no license yet)"| I["Issue First License (Transaction):<br/>1. Lookup or insert Drivers row<br/>2. Insert licenses row (issue_reason = 1, active = 1)<br/>3. Set applications.application_status = 3 (Completed)"]
```

---

## 3. License Renewal & Replacement Transactions

Verified in [`RenewLicenseDataSource`](../../lib/features/applications/driving_license_services/renew_license_app/data/data_sources/renew_license_data_sources.dart) and [`ReplaceLicenseDataSource`](../../lib/features/applications/replace_license/data/data_sources/replace_license_data_source.dart).

```mermaid
flowchart LR
    subgraph Renew["Renew Expired License"]
        R1["Load old license"] --> R2{"isActive == true AND<br/>expirationDay < today?"}
        R2 -->|"No"| RE["DatabaseQueryException"]
        R2 -->|"Yes"| R3["Transaction:<br/>1. Insert Application (Type 2, Completed)<br/>2. Insert License (issue_reason = 2, new validity)<br/>3. Deactivate old License (is_active = 0)"]
    end

    subgraph Replace["Replace Lost or Damaged License"]
        P1["Load old license"] --> P2{"isActive == true?"}
        P2 -->|"No"| PE["DatabaseQueryException"]
        P2 -->|"Yes"| P3["Transaction:<br/>1. Insert Application (Type 3 Lost or 4 Damaged, Completed)<br/>2. Insert License (issue_reason = 3 or 4, preserves expirationDate, paid_fees = 0)<br/>3. Deactivate old License (is_active = 0)"]
    end
```

---

## 4. International License Issuance

Verified in [`InternationalLicensesLocalDataSource.issueInternationalLicense`](../../lib/features/licenses/international_license/data/data_sources/international_licenses_local_data_sources.dart).

1. Load the selected local license from `licenses` and verify `license_class == 3` (Class 3 - Ordinary driving license).
2. Query `InternationalLicenses` to confirm the driver does not already have an active international license within `[IssueDate, ExpirationDate]`.
3. Look up the driver's `person_id` in `Drivers` and the application fee for Type `6` (`New International License`) in `application_types`.
4. Inside a transaction, insert a completed `applications` record (Type `6`) and insert a 1-year active `InternationalLicenses` record linked to `IssuedUsingLocalLicenseID`.

---

## 5. License Detainment & Release

Verified in [`DetainLicensesLocalDataSource`](../../lib/features/licenses/detain_licenses/data/data_sources/detain_licenses_local_data_sources.dart) and [`ReleaseDetainedLicenseDataSource`](../../lib/features/applications/release_detained_license/data/data_sources/release_detained_license_data_source.dart).

- **Detain:** Checks whether a license is already detained (`isLicenseDetained`), then inserts a record into `DetainedLicenses` with `FineFees`, `DetainDate`, `CreatedByUserID`, and `IsReleased = 0`.
- **Release:** Inside a transaction:
  1. Loads the `DetainedLicenses` row and confirms `IsReleased != 1`.
  2. Resolves `License` -> `Drivers` -> `PersonID`.
  3. Inserts a completed `applications` record (Type `5` — Release Detained Driving License).
  4. Updates `DetainedLicenses` (`IsReleased = 1`, `ReleaseDate`, `ReleasedByUserID`, `ReleaseApplicationID`).
