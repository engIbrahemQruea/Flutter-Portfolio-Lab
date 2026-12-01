import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/applications/application_types/data/data_sources/application_type_table.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_table.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_table.dart';
import 'package:dvld/features/licenses/international_license/data/data_sources/international_licenses_table.dart';
import 'package:dvld/features/licenses/international_license/data/models/international_license_model.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/param/international_license_issue_result.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/param/issue_international_license_param.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_table.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';
import 'package:sqflite/sqflite.dart';

class InternationalLicensesLocalDataSource {
  InternationalLicensesLocalDataSource(this._appDatabase);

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

  Future<InternationalLicenseModel> getInternationalLicenseInfoById({
    required int internationalLicenseId,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.query(
        InternationalLicensesTable.tableName,
        where: '${InternationalLicensesTable.colInternationalLicenseID} = ?',
        whereArgs: [internationalLicenseId],
        limit: 1,
      );

      final firstRow = result.firstOrNull;
      if (firstRow == null) {
        throw RecordNotFoundException(
          'International license with ID $internationalLicenseId does not exist.',
        );
      }

      return InternationalLicenseModel.fromMap(firstRow);
    }, fallbackMessage: 'Failed to get international license by ID.');
  }

  Future<int?> getActiveInternationalLicenseIDByDriverID({
    required int driverId,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final results = await db.rawQuery(
        '''
          SELECT ${InternationalLicensesTable.colInternationalLicenseID}
          FROM ${InternationalLicensesTable.tableName}
          WHERE ${InternationalLicensesTable.colDriverID} = ?
            AND datetime('now') BETWEEN
                datetime(${InternationalLicensesTable.colIssueDate})
                AND datetime(${InternationalLicensesTable.colExpirationDate})
          ORDER BY ${InternationalLicensesTable.colExpirationDate} DESC
          LIMIT 1;
          ''',
        [driverId],
      );

      final id = results
          .firstOrNull?[InternationalLicensesTable.colInternationalLicenseID];
      return id is int ? id : null;
    }, fallbackMessage: 'Failed to get active international license.');
  }

  Future<List<InternationalLicenseModel>> getDriverInternationalLicenses({
    required int driverId,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.query(
        InternationalLicensesTable.tableName,
        where: '${InternationalLicensesTable.colDriverID} = ?',
        whereArgs: [driverId],
        orderBy: '${InternationalLicensesTable.colExpirationDate} DESC',
      );

      if (result.isEmpty) {
        throw RecordNotFoundException(
          'No international licenses found for driver ID $driverId.',
        );
      }

      return result.map(InternationalLicenseModel.fromMap).toList();
    }, fallbackMessage: 'Failed to get driver international licenses.');
  }

  Future<List<InternationalLicenseModel>> getAllInternationalLicenses() {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.query(
        InternationalLicensesTable.tableName,
        orderBy:
            '${InternationalLicensesTable.colIsActive}, ${InternationalLicensesTable.colExpirationDate} DESC',
      );

      return result.map(InternationalLicenseModel.fromMap).toList();
    }, fallbackMessage: 'Failed to get all international licenses.');
  }

  Future<int> addNewInternationalLicense({
    required InternationalLicenseModel internationalLicenseModel,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      return db.transaction<int>((txn) async {
        await txn.update(
          InternationalLicensesTable.tableName,
          {InternationalLicensesTable.colIsActive: 0},
          where: '${InternationalLicensesTable.colDriverID} = ?',
          whereArgs: [internationalLicenseModel.driverId],
        );

        return txn.insert(
          InternationalLicensesTable.tableName,
          internationalLicenseModel.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });
    }, fallbackMessage: 'Failed to add new international license.');
  }

  Future<bool> updateInternationalLicense({
    required InternationalLicenseModel internationalLicenseModel,
  }) {
    return _guard(() async {
      final id = internationalLicenseModel.internationalLicenseId;
      if (id == null) {
        throw const DatabaseQueryException(
          'Cannot update international license without internationalLicenseId.',
        );
      }

      final db = await _appDatabase.database;
      final rowsAffected = await db.update(
        InternationalLicensesTable.tableName,
        internationalLicenseModel.toMap(),
        where: '${InternationalLicensesTable.colInternationalLicenseID} = ?',
        whereArgs: [id],
      );

      return rowsAffected > 0;
    }, fallbackMessage: 'Failed to update international license.');
  }

  Future<IssueInternationalLicenseResult> issueInternationalLicense({
    required IssueInternationalLicenseParam param,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;

      return db.transaction<IssueInternationalLicenseResult>((txn) async {
        // 1. Load the local license.
        final licenseRows = await txn.query(
          LicenseTable.tableName,
          where: '${LicenseTable.colId} = ?',
          whereArgs: [param.licenseID],
          limit: 1,
        );

        final licenseRow = licenseRows.firstOrNull;
        if (licenseRow == null) {
          throw const RecordNotFoundException('Local license not found.');
        }

        final oldLicense = LicenseModel.fromMap(licenseRow);
        final localLicenseId = oldLicense.licenseID;
        if (localLicenseId == null) {
          throw const DatabaseQueryException('Local license ID is missing.');
        }

        if (oldLicense.licenseClass != 3) {
          throw const DatabaseQueryException(
            'The selected local license is not eligible for an international license.',
          );
        }

        // 2. Check if the driver already has an active international license.
        final activeInternationalRows = await txn.rawQuery(
          '''
            SELECT ${InternationalLicensesTable.colInternationalLicenseID}
            FROM ${InternationalLicensesTable.tableName}
            WHERE ${InternationalLicensesTable.colDriverID} = ?
              AND datetime('now') BETWEEN
                  datetime(${InternationalLicensesTable.colIssueDate})
                  AND datetime(${InternationalLicensesTable.colExpirationDate})
            ORDER BY ${InternationalLicensesTable.colExpirationDate} DESC
            LIMIT 1;
            ''',
          [oldLicense.driverId],
        );

        if (activeInternationalRows.isNotEmpty) {
          throw const DatabaseQueryException(
            'The driver already has an active international license.',
          );
        }

        // 3. Load the driver.
        final driverRows = await txn.query(
          DriversTable.tableName,
          where: '${DriversTable.colDriverID} = ?',
          whereArgs: [oldLicense.driverId],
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

        // 4. Load the application type fees.
        final applicationTypeRows = await txn.query(
          ApplicationTypeTable.tableName,
          where: '${ApplicationTypeTable.colId} = ?',
          whereArgs: [
            EnumApplicationTypes.newInternationalDrivingLicense.value,
          ],
          limit: 1,
        );

        final appTypeRow = applicationTypeRows.firstOrNull;
        if (appTypeRow == null) {
          throw const RecordNotFoundException('Application type not found.');
        }

        final appFees = (appTypeRow[ApplicationTypeTable.colFees] as num)
            .toDouble();

        // 5. Capture one timestamp and create the new application.
        final now = DateTime.now();

        final applicationModel = ApplicationModel(
          applicantPersonId: personId,
          applicationDate: now,
          applicationTypeId:
              EnumApplicationTypes.newInternationalDrivingLicense.value,
          applicationStatus: ApplicationStatus.completed,
          lastStatusDate: now,
          paidFees: appFees,
          createdByUserId: param.createdUserID,
        );

        final applicationId = await txn.insert(
          ApplicationTable.tableName,
          applicationModel.toMap(),
        );

        if (applicationId <= 0) {
          throw const DatabaseQueryException(
            'Failed to create the new international application.',
          );
        }

        // 6. Create the new international license.
        final internationalLicenseModel = InternationalLicenseModel(
          applicationId: applicationId,
          driverId: oldLicense.driverId,
          issuedUsingLocalLicenseId: localLicenseId,
          issueDate: now,
          expirationDate: now.addOneYear()!,
          isActive: true,
          createdByUserID: param.createdUserID,
        );

        final newInternationalLicenseId = await txn.insert(
          InternationalLicensesTable.tableName,
          internationalLicenseModel.toMap(),
        );

        if (newInternationalLicenseId <= 0) {
          throw const DatabaseQueryException(
            'Failed to create the new international license.',
          );
        }

        return (
          iLApplicationID: applicationId,
          interLocalLicenseID: newInternationalLicenseId,
        );
      });
    }, fallbackMessage: 'Failed to create the new international license.');
  }
}
