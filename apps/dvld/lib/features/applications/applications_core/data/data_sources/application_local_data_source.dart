import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_table.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_table.dart';

class ApplicationLocalDataSource {
  const ApplicationLocalDataSource(this._appDatabase);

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

  Future<ApplicationModel> getApplicationInfoByID({
    required int applicationId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          ApplicationTable.tableName,
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [applicationId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'Application with ID $applicationId does not exist.',
          );
        }

        return ApplicationModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to get application by ID.',
    );
  }

  Future<List<ApplicationModel>> getAllApplications() {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(ApplicationTable.tableName);
        return result.map(ApplicationModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to get all applications.',
    );
  }

  Future<int> addNewApplication({
    required ApplicationModel applicationModel,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final id = await db.insert(
          ApplicationTable.tableName,
          applicationModel.toMap(),
        );

        if (id <= 0) {
          throw const DatabaseQueryException(
            'Failed to add new application in database.',
          );
        }

        return id;
      },
      fallbackMessage: 'Failed to add new application in database.',
    );
  }

  Future<bool> updateApplication({
    required ApplicationModel applicationModel,
  }) {
    return _guard(
      () async {
        final id = applicationModel.applicationId;
        if (id == null) {
          throw const DatabaseQueryException(
            'Cannot update application without applicationId.',
          );
        }

        final db = await _appDatabase.database;
        final rowsUpdated = await db.update(
          ApplicationTable.tableName,
          applicationModel.toMap(),
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [id],
        );

        if (rowsUpdated == 0) {
          throw RecordNotFoundException(
            'Application with ID $id not found to update.',
          );
        }

        return true;
      },
      fallbackMessage: 'Failed to update application.',
    );
  }

  Future<bool> deleteApplication({required int applicationId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final rowsDeleted = await db.delete(
          ApplicationTable.tableName,
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [applicationId],
        );

        if (rowsDeleted == 0) {
          throw RecordNotFoundException(
            'Application with ID $applicationId not found to delete.',
          );
        }

        return true;
      },
      fallbackMessage: 'Failed to delete application.',
    );
  }

  Future<bool> isApplicationExist({required int applicationId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          ApplicationTable.tableName,
          columns: [ApplicationTable.colId],
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [applicationId],
          limit: 1,
        );
        return result.isNotEmpty;
      },
      fallbackMessage: 'Failed to check if application exists.',
    );
  }

  Future<int> getActiveApplicationID({
    required int personId,
    required int applicationTypeId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          ApplicationTable.tableName,
          columns: [ApplicationTable.colId],
          where:
              '${ApplicationTable.colApplicantPersonId} = ? AND ${ApplicationTable.colApplicationTypeId} = ? AND ${ApplicationTable.colApplicationStatus} = ?',
          whereArgs: [personId, applicationTypeId, 1],
          limit: 1,
        );

        if (result case [{ApplicationTable.colId: final int applicationId}]) {
          return applicationId;
        }

        throw const RecordNotFoundException(
          'Active application does not exist.',
        );
      },
      fallbackMessage: 'Failed to get active application ID.',
    );
  }

  Future<int> getActiveApplicationIDForLicenseClass({
    required int personId,
    required int applicationTypeId,
    required int licenseClassId,
  }) {
    const query = '''
      SELECT App.${ApplicationTable.colId}
      FROM ${ApplicationTable.tableName} App
      INNER JOIN ${LocalDrivingLicenseApplicationTable.tableName} LocalApp
        ON App.${ApplicationTable.colId} = LocalApp.${LocalDrivingLicenseApplicationTable.colApplicationId}
      WHERE App.${ApplicationTable.colApplicantPersonId} = ?
        AND App.${ApplicationTable.colApplicationTypeId} = ?
        AND LocalApp.${LocalDrivingLicenseApplicationTable.colLicenseClassId} = ?
        AND App.${ApplicationTable.colApplicationStatus} = 1
      LIMIT 1;
    ''';

    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(query, [
          personId,
          applicationTypeId,
          licenseClassId,
        ]);

        if (result case [{ApplicationTable.colId: final int applicationId}]) {
          return applicationId;
        }

        return -1;
      },
      fallbackMessage: 'Failed to get active application ID for license class.',
    );
  }

  Future<bool> updateApplicationStatus({
    required int applicationId,
    required int status,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final rowsUpdated = await db.update(
          ApplicationTable.tableName,
          {
            ApplicationTable.colApplicationStatus: status,
            ApplicationTable.colApplicationDate:
                DateTime.now().toIso8601String(),
          },
          where: '${ApplicationTable.colId} = ?',
          whereArgs: [applicationId],
        );

        if (rowsUpdated == 0) {
          throw RecordNotFoundException(
            'Application with ID $applicationId not found to update status.',
          );
        }

        return true;
      },
      fallbackMessage: 'Failed to update application status.',
    );
  }

  Future<bool> doesPersonHaveActiveApplication({
    required int personId,
    required int applicationTypeId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          ApplicationTable.tableName,
          columns: [ApplicationTable.colId],
          where:
              '${ApplicationTable.colApplicantPersonId} = ? AND ${ApplicationTable.colApplicationTypeId} = ? AND ${ApplicationTable.colApplicationStatus} = ?',
          whereArgs: [personId, applicationTypeId, 1],
          limit: 1,
        );
        return result.isNotEmpty;
      },
      fallbackMessage: 'Failed to check if person has an active application.',
    );
  }
}