import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_table.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/issue_first_license/issue_first_license_data_source.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/license_class_table.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_table.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/models/license_class_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/models/local_driving_license_application_model.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_table.dart';
import 'package:dvld/features/drivers/data/models/driver_model.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_table.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';

class IssueFirstLicenseDataSourceImpl implements IssueFirstLicenseDataSource {
  const IssueFirstLicenseDataSourceImpl(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<T> _guard<T>(
    Future<T> Function() action, {
    required String fallbackMessage,
  }) async {
    try {
      return await action();
    } catch (error) {
      throw DatabaseErrorMapper.map(error, fallbackMessage: fallbackMessage);
    }
  }

  @override
  Future<int> issueFirstLicense({
    required int localDLApplicationId,
    String? notes,
    required int createdByUserId,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;

      return db.transaction<int>((txn) async {
        // 1. Read the local driving license application.
        final localApplicationRows = await txn.query(
          LocalDrivingLicenseApplicationTable.tableName,
          where: '${LocalDrivingLicenseApplicationTable.colId} = ?',
          whereArgs: [localDLApplicationId],
          limit: 1,
        );

        final localAppRow = localApplicationRows.firstOrNull;
        if (localAppRow == null) {
          throw const RecordNotFoundException(
            'Local driving license application not found.',
          );
        }

        final localApplicationModel =
            LocalDrivingLicenseApplicationModel.fromMap(localAppRow);

        // 2. Read the application.
        final applicationRows = await txn.query(
          ApplicationTable.tableName,
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [localApplicationModel.applicationId],
          limit: 1,
        );

        final applicationRow = applicationRows.firstOrNull;
        if (applicationRow == null) {
          throw const RecordNotFoundException('Application not found.');
        }

        final applicationPersonId =
            applicationRow[ApplicationTable.colApplicantPersonId];
        if (applicationPersonId is! int || applicationPersonId <= 0) {
          throw const DatabaseQueryException(
            'Invalid applicant person ID on application.',
          );
        }

        // 3. Read the license class.
        final licenseClassRows = await txn.query(
          LicenseClassTable.tableName,
          where: '${LicenseClassTable.colId} = ?',
          whereArgs: [localApplicationModel.licenseClassId],
          limit: 1,
        );

        final licenseClassRow = licenseClassRows.firstOrNull;
        if (licenseClassRow == null) {
          throw const RecordNotFoundException('License class not found.');
        }

        final licenseClassModel = LicenseClassModel.fromMap(licenseClassRow);
        final licenseClassId = licenseClassModel.licenseClassId;
        if (licenseClassId == null) {
          throw const DatabaseQueryException('License class ID is missing.');
        }

        // 4. Find the driver or create one.
        final driverRows = await txn.query(
          DriversTable.tableName,
          where: '${DriversTable.colPersonID} = ?',
          whereArgs: [applicationPersonId],
          limit: 1,
        );

        final existingDriverId =
            driverRows.firstOrNull?[DriversTable.colDriverID];
        final int driverId;

        if (existingDriverId is int) {
          driverId = existingDriverId;
        } else {
          final driverModel = DriverModel(
            personID: applicationPersonId,
            createdDate: DateTime.now(),
            createdByUserID: createdByUserId,
          );

          driverId = await txn.insert(
            DriversTable.tableName,
            driverModel.toMap(),
          );
        }

        // 5. Prepare and insert the license.
        final issueDate = DateTime.now();

        final expirationDate = DateTime(
          issueDate.year + licenseClassModel.defaultValidityLength,
          issueDate.month,
          issueDate.day,
        );

        final licenseModel = LicenseModel(
          applicationId: localApplicationModel.applicationId,
          driverId: driverId,
          licenseClass: licenseClassId,
          issueDate: issueDate,
          expirationDate: expirationDate,
          paidFees: licenseClassModel.classFees,
          isActive: true,
          issueReason: IssueReason.firstTime,
          notes: notes,
          createdByUserId: createdByUserId,
        );

        final licenseId = await txn.insert(
          LicenseTable.tableName,
          licenseModel.toMap(),
        );

        // 6. Complete the application.
        // Replace 3 with your defined application-status value.
        final updatedRows = await txn.update(
          ApplicationTable.tableName,
          {ApplicationTable.colApplicationStatus: 3},
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [localApplicationModel.applicationId],
        );

        if (updatedRows == 0) {
          throw const DatabaseQueryException(
            'Failed to complete the application.',
          );
        }

        return licenseId;
      });
    }, fallbackMessage: 'Failed to issue first license.');
  }
}
