# DVLD Database Schema & Persistence Architecture

DVLD uses a local **SQLite** database (`dvld_database.db`, schema version `1`) managed by the `AppDatabase` singleton in [`lib/core/database/app_database.dart`](../../lib/core/database/app_database.dart).

---

## 1. Initialization & Desktop FFI Configuration

- **Singleton & Lifecycle:** `AppDatabase` exposes a lazy `database` getter that opens `dvld_database.db` under `getDatabasesPath()`.
- **Desktop Support:** On Windows, Linux, and macOS (`Platform.isWindows || Platform.isLinux || Platform.isMacOS`), `lib/main.dart` and `bootstrapApp()` in [`lib/core/config/app_bootstrap.dart`](../../lib/core/config/app_bootstrap.dart) call `sqfliteFfiInit()` and assign `databaseFactory = databaseFactoryFfi`.
- **Foreign Keys:** `onConfigure` executes `PRAGMA foreign_keys = ON` on every database open so referential integrity and `ON DELETE RESTRICT` constraints are enforced.
- **Modular Table Registration:** `setupGetIt()` in [`lib/core/di/dependency_injection.dart`](../../lib/core/di/dependency_injection.dart) registers 17 `AppTable` implementations before opening the database. During `onCreate`, `AppDatabase` executes `table.onCreate(db, version)` in registration order, creating **14 base tables** and **4 SQL views**, and inserting initial seed records.
- **Migrations:** `AppTable.onUpgrade` is currently unimplemented (all concrete table/view classes throw `UnimplementedError()`). Schema version remains `1`.

---

## 2. Entity Relationship Diagram

> **Verified Relationships Only:** The diagram below reflects only foreign keys explicitly declared in the `CREATE TABLE` statements. Note that `applications` also accepts `retakeTestApplicationID` references from `TestAppointments` and `releaseApplicationID` references from `DetainedLicenses`.

```mermaid
erDiagram
    countries ||--o{ people : "nationality_country_id"
    people ||--o| users : "person_id (UNIQUE)"
    people ||--o{ applications : "applicant_person_id"
    people ||--o{ Drivers : "PersonID"

    application_types ||--o{ applications : "application_type_id"
    users ||--o{ applications : "created_by_user_id"

    applications ||--o{ local_driving_license_applications : "application_id"
    license_classes ||--o{ local_driving_license_applications : "license_class_id"

    local_driving_license_applications ||--o{ TestAppointments : "LocalDrivingLicenseApplicationID"
    test_types ||--o{ TestAppointments : "TestTypeID"
    users ||--o{ TestAppointments : "CreatedByUserID"
    applications ||--o{ TestAppointments : "RetakeTestApplicationID (nullable)"

    TestAppointments ||--o{ tests : "test_appointment_id"
    users ||--o{ tests : "created_by_user_id"

    applications ||--o{ licenses : "application_id"
    Drivers ||--o{ licenses : "driver_id"
    license_classes ||--o{ licenses : "license_class"
    users ||--o{ licenses : "created_by_user_id"
    users ||--o{ Drivers : "CreatedByUserID"

    applications ||--o{ InternationalLicenses : "ApplicationID"
    Drivers ||--o{ InternationalLicenses : "DriverID"
    licenses ||--o{ InternationalLicenses : "IssuedUsingLocalLicenseID"
    users ||--o{ InternationalLicenses : "CreatedByUserID"

    licenses ||--o{ DetainedLicenses : "LicenseID"
    users ||--o{ DetainedLicenses : "CreatedByUserID"
    users ||--o{ DetainedLicenses : "ReleasedByUserID (nullable)"
    applications ||--o{ DetainedLicenses : "ReleaseApplicationID (nullable)"
```

---

## 3. Base Tables Reference

### 3.1 `countries` & `people` (`PeopleTable`)

Defined in [`lib/features/people/data/data_sources/local_data_sources/people_table.dart`](../../lib/features/people/data/data_sources/local_data_sources/people_table.dart).

- **`countries`**
  - `country_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
  - `country_name` (`TEXT NOT NULL`)
  - Seeded with 193 countries (`1`–`193`).
- **`people`**
  - `person_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
  - `national_no` (`TEXT NOT NULL UNIQUE`)
  - `first_name` (`TEXT NOT NULL`), `second_name` (`TEXT NOT NULL`), `third_name` (`TEXT`), `last_name` (`TEXT NOT NULL`)
  - `date_of_birth` (`TEXT NOT NULL`), `gender` (`INTEGER NOT NULL DEFAULT 0`)
  - `address` (`TEXT NOT NULL`), `phone` (`TEXT NOT NULL`), `email` (`TEXT`)
  - `nationality_country_id` (`INTEGER NOT NULL`) -> `FOREIGN KEY` referencing `countries(country_id) ON UPDATE CASCADE ON DELETE RESTRICT`
  - `image_path` (`TEXT`)
  - Seeded with 7 sample person records.

### 3.2 `users` (`UserTable`)

Defined in [`lib/features/manage_users/data/datasources/user_table.dart`](../../lib/features/manage_users/data/datasources/user_table.dart).

- `user_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `person_id` (`INTEGER NOT NULL UNIQUE`) -> `FOREIGN KEY` referencing `people(person_id) ON UPDATE CASCADE ON DELETE RESTRICT`
- `user_name` (`TEXT NOT NULL UNIQUE`)
- `password` (`TEXT NOT NULL`)
- `is_active` (`INTEGER NOT NULL DEFAULT 1`)
- Seeded with 3 sample user accounts (2 active, 1 inactive).

### 3.3 `application_types` (`ApplicationTypeTable`)

Defined in [`lib/features/applications/application_types/data/data_sources/application_type_table.dart`](../../lib/features/applications/application_types/data/data_sources/application_type_table.dart).

- `application_type_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `application_type_title` (`TEXT NOT NULL`)
- `application_fees` (`REAL NOT NULL DEFAULT 0.0`)
- Seeded with 7 application types:
  1. `New Local Driving License Service` (`15.00`)
  2. `Renew Driving License Service` (`7.00`)
  3. `Replacement for a Lost Driving License` (`10.00`)
  4. `Replacement for a Damaged Driving License` (`5.00`)
  5. `Release Detained Driving Licsense` (`15.00`)
  6. `New International License` (`51.00`)
  7. `Retake Test` (`5.00`)

### 3.4 `test_types` (`TestTypeTable`)

Defined in [`lib/features/tests/test_types/data/data_sources/test_type_table.dart`](../../lib/features/tests/test_types/data/data_sources/test_type_table.dart).

- `test_type_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `test_type_title` (`TEXT NOT NULL`)
- `test_type_description` (`TEXT NOT NULL`)
- `test_type_fees` (`REAL NOT NULL DEFAULT 0.0`)
- Seeded with 3 sequential test types:
  1. `Vision Test` (`10.00`)
  2. `Written (Theory) Test` (`20.00`)
  3. `Practical (Street) Test` (`35.00`)

### 3.5 `license_classes` (`LicenseClassTable`)

Defined in [`lib/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/license_class_table.dart`](../../lib/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/license_class_table.dart).

- `license_class_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `class_name` (`TEXT NOT NULL`), `class_description` (`TEXT NOT NULL`)
- `minimum_allowed_age` (`INTEGER NOT NULL DEFAULT 18`)
- `default_validity_length` (`INTEGER NOT NULL DEFAULT 1`)
- `class_fees` (`REAL NOT NULL DEFAULT 0.0`)
- Seeded with 7 classes (`Class 1 - Small Motorcycle` through `Class 7 - Truck and heavy vehicle`).

### 3.6 `applications` (`ApplicationTable`)

Defined in [`lib/features/applications/applications_core/data/data_sources/application_table.dart`](../../lib/features/applications/applications_core/data/data_sources/application_table.dart).

- `application_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `applicant_person_id` (`INTEGER NOT NULL`) -> `people(person_id) ON DELETE RESTRICT`
- `application_date` (`TEXT NOT NULL`)
- `application_type_id` (`INTEGER NOT NULL`) -> `application_types(application_type_id) ON DELETE RESTRICT`
- `application_status` (`INTEGER NOT NULL DEFAULT 1`) — `1`: New, `2`: Cancelled, `3`: Completed
- `last_status_date` (`TEXT NOT NULL`)
- `paid_fees` (`REAL NOT NULL`)
- `created_by_user_id` (`INTEGER NOT NULL`) -> `users(user_id) ON DELETE RESTRICT`
- Seeded with 20 sample applications.

### 3.7 `local_driving_license_applications` (`LocalDrivingLicenseApplicationTable`)

Defined in [`lib/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_table.dart`](../../lib/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_table.dart).

- `local_driving_license_application_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `application_id` (`INTEGER NOT NULL`) -> `applications(application_id) ON DELETE RESTRICT`
- `license_class_id` (`INTEGER NOT NULL`) -> `license_classes(license_class_id) ON DELETE RESTRICT`
- Seeded with 5 local driving license applications.

### 3.8 `TestAppointments` (`TestAppointmentsTable`)

Defined in [`lib/features/tests/test_appointments/data/data_sources/test_appointments_table.dart`](../../lib/features/tests/test_appointments/data/data_sources/test_appointments_table.dart).

- `TestAppointmentID` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `TestTypeID` (`INTEGER NOT NULL`) -> `test_types(test_type_id)`
- `LocalDrivingLicenseApplicationID` (`INTEGER NOT NULL`) -> `local_driving_license_applications(local_driving_license_application_id)`
- `AppointmentDate` (`TEXT NOT NULL`)
- `PaidFees` (`REAL NOT NULL`)
- `CreatedByUserID` (`INTEGER NOT NULL`) -> `users(user_id)`
- `IsLocked` (`INTEGER NOT NULL DEFAULT 0`)
- `RetakeTestApplicationID` (`INTEGER`, nullable) -> `applications(application_id)`
- Seeded with 20 test appointments.

### 3.9 `tests` (`TestTable`)

Defined in [`lib/features/tests/tests_core/data/data_sources/test_table.dart`](../../lib/features/tests/tests_core/data/data_sources/test_table.dart).

- `test_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `test_appointment_id` (`INTEGER NOT NULL`) -> `TestAppointments(TestAppointmentID)`
- `test_result` (`INTEGER NOT NULL`) — `0`: Fail, `1`: Pass
- `notes` (`TEXT`, nullable)
- `created_by_user_id` (`INTEGER NOT NULL`) -> `users(user_id)`
- Seeded with 19 test results.

### 3.10 `Drivers` (`DriversTable`)

Defined in [`lib/features/drivers/data/data_sources/drivers_table.dart`](../../lib/features/drivers/data/data_sources/drivers_table.dart).

- `DriverID` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `PersonID` (`INTEGER NOT NULL`) -> `people(person_id)`
- `CreatedByUserID` (`INTEGER NOT NULL`) -> `users(user_id)`
- `CreatedDate` (`TEXT NOT NULL`)
- Seeded with 4 driver records.

### 3.11 `licenses` (`LicenseTable`)

Defined in [`lib/features/licenses/licenses_core/data/data_sources/license_table.dart`](../../lib/features/licenses/licenses_core/data/data_sources/license_table.dart).

- `license_id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `application_id` (`INTEGER NOT NULL`) -> `applications(application_id)`
- `driver_id` (`INTEGER NOT NULL`) -> `Drivers(DriverID)`
- `license_class` (`INTEGER NOT NULL`) -> `license_classes(license_class_id)`
- `issue_date` (`TEXT NOT NULL`), `expiration_date` (`TEXT NOT NULL`), `notes` (`TEXT`)
- `paid_fees` (`REAL NOT NULL`)
- `is_active` (`INTEGER NOT NULL DEFAULT 1`)
- `issue_reason` (`INTEGER NOT NULL DEFAULT 1`) — `1`: First Time, `2`: Renew, `3`: Replacement for Damaged, `4`: Replacement for Lost
- `created_by_user_id` (`INTEGER NOT NULL`) -> `users(user_id)`
- Seeded with 6 license records.

### 3.12 `InternationalLicenses` (`InternationalLicensesTable`)

Defined in [`lib/features/licenses/international_license/data/data_sources/international_licenses_table.dart`](../../lib/features/licenses/international_license/data/data_sources/international_licenses_table.dart).

- `InternationalLicenseID` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `ApplicationID` (`INTEGER NOT NULL`) -> `applications(application_id)`
- `DriverID` (`INTEGER NOT NULL`) -> `Drivers(DriverID)`
- `IssuedUsingLocalLicenseID` (`INTEGER NOT NULL`) -> `licenses(license_id)`
- `IssueDate` (`TEXT NOT NULL`), `ExpirationDate` (`TEXT NOT NULL`)
- `IsActive` (`INTEGER NOT NULL`)
- `CreatedByUserID` (`INTEGER NOT NULL`) -> `users(user_id)`
- Seeded with 2 international license records.

### 3.13 `DetainedLicenses` (`DetainedLicensesTable`)

Defined in [`lib/features/licenses/detain_licenses/data/data_sources/detain_licenses_table.dart`](../../lib/features/licenses/detain_licenses/data/data_sources/detain_licenses_table.dart).

- `DetainID` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
- `LicenseID` (`INTEGER NOT NULL`) -> `licenses(license_id)`
- `DetainDate` (`TEXT NOT NULL`), `FineFees` (`REAL NOT NULL`)
- `CreatedByUserID` (`INTEGER NOT NULL`) -> `users(user_id)`
- `IsReleased` (`INTEGER NOT NULL DEFAULT 0`)
- `ReleaseDate` (`TEXT`, nullable)
- `ReleasedByUserID` (`INTEGER`, nullable) -> `users(user_id)`
- `ReleaseApplicationID` (`INTEGER`, nullable) -> `applications(application_id)`
- Seeded with 3 detain records.

---

## 4. SQL Views

| View Name | Defining Class | Joined Sources | Purpose |
|---|---|---|---|
| `local_driving_license_applications_view` | `LocalDrivingLicenseApplicationViewTable` | `local_driving_license_applications`, `applications`, `license_classes`, `people`, `tests`, `TestAppointments` | Projects applicant full name, national number, class name, status label, and `passed_test_count`. |
| `Drivers_View` | `DriversView` | `Drivers`, `people`, `licenses` | Projects driver info, full name, national number, and active local license count (`NumberOfActiveLicenses`). |
| `TestAppointments_View` | `TestAppointmentsViewTable` | `TestAppointments`, `test_types`, `local_driving_license_applications`, `applications`, `people`, `license_classes` | Projects appointment rows with test type title, license class, applicant full name, and lock flag. |
| `DetainedLicenses_View` | `DetainedLicensesView` | `DetainedLicenses`, `licenses`, `Drivers`, `people` | Projects detain/release status, fine fees, person ID, national number, full name, and release application ID. |
