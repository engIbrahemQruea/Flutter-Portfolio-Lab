import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_table.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/release_detained_license/domain/entities/param/release_detained_license_param.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_table.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_table.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/detain_licenses_model.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_table.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';

class ReleaseDetainedLicenseDataSource {
  const ReleaseDetainedLicenseDataSource(this._appDatabase);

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

  Future<int> releaseDetainLicense({
    required ReleaseDetainedLicenseParam param,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;

        return db.transaction<int>((txn) async {
          // 1. Load the detain record.
          final detainLicenseRows = await txn.query(
            DetainedLicensesTable.tableName,
            where: '${DetainedLicensesTable.colDetainID} = ?',
            whereArgs: [param.detainId],
            limit: 1,
          );

          final detainRow = detainLicenseRows.firstOrNull;
          if (detainRow == null) {
            throw const RecordNotFoundException('Detain record not found.');
          }

          final detainLicense = DetainedLicensesModel.fromMap(detainRow);

          if (detainLicense.isReleased == 1) {
            throw const DatabaseQueryException(
              'This license has already been released.',
            );
          }

          // 2. Load the license.
          final licenseRows = await txn.query(
            LicenseTable.tableName,
            where: '${LicenseTable.colId} = ?',
            whereArgs: [detainLicense.licenseID],
            limit: 1,
          );

          final licenseRow = licenseRows.firstOrNull;
          if (licenseRow == null) {
            throw const RecordNotFoundException('License not found.');
          }

          final licenseModel = LicenseModel.fromMap(licenseRow);

          // 3. Load the driver.
          final driverRows = await txn.query(
            DriversTable.tableName,
            where: '${DriversTable.colDriverID} = ?',
            whereArgs: [licenseModel.driverId],
            limit: 1,
          );

          final driverRow = driverRows.firstOrNull;
          if (driverRow == null) {
            throw const RecordNotFoundException('Driver not found.');
          }

          final personId = driverRow[DriversTable.colPersonID];
          if (personId is! int || personId <= 0) {
            throw const DatabaseQueryException(
              'The driver does not have a valid person ID.',
            );
          }

          // 4. Create the release application.
          final now = DateTime.now();

          final applicationModel = ApplicationModel(
            applicantPersonId: personId,
            applicationDate: now,
            applicationTypeId:
                EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            applicationStatus: ApplicationStatus.completed,
            lastStatusDate: now,
            paidFees: param.applicationTypeFees,
            createdByUserId: param.releaseByUserId,
          );

          final applicationId = await txn.insert(
            ApplicationTable.tableName,
            applicationModel.toMap(),
          );

          if (applicationId <= 0) {
            throw const DatabaseQueryException(
              'Failed to create the release application.',
            );
          }

          // 5. Mark the detain record as released.
          final updateValues = {
            DetainedLicensesTable.colIsReleased: 1,
            DetainedLicensesTable.colReleaseDate: now.toIso8601String(),
            DetainedLicensesTable.colReleasedByUserID: param.releaseByUserId,
            DetainedLicensesTable.colReleaseApplicationID: applicationId,
          };

          final rowsAffected = await txn.update(
            DetainedLicensesTable.tableName,
            updateValues,
            where: '''
              ${DetainedLicensesTable.colDetainID} = ?
              AND ${DetainedLicensesTable.colIsReleased} = 0
            ''',
            whereArgs: [detainLicense.detainLicenseID],
          );

          if (rowsAffected <= 0) {
            throw const DatabaseQueryException(
              'Failed to update detain license.',
            );
          }

          return applicationId;
        });
      },
      fallbackMessage: 'Failed to release the detained license.',
    );
  }
}