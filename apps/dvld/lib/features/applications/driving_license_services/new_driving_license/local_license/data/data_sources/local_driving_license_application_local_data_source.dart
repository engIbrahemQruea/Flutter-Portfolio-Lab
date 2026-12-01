import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_table.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/license_class_table.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_table.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_view_table.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/models/license_class_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/models/local_driving_license_application_item_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/models/local_driving_license_application_model.dart';

class LocalDrivingLicenseApplicationLocalDataSource {
  const LocalDrivingLicenseApplicationLocalDataSource(this.appDatabase);

  final AppDatabase appDatabase;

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

  Future<LocalDrivingLicenseApplicationModel>
  getLocalDrivingLicenseApplicationInfoByID({
    required int localDriLiceApplicationId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          LocalDrivingLicenseApplicationTable.tableName,
          where: '${LocalDrivingLicenseApplicationTable.colId} = ?',
          whereArgs: [localDriLiceApplicationId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'Local driving license application ID $localDriLiceApplicationId does not exist.',
          );
        }

        return LocalDrivingLicenseApplicationModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to get Local Application by ID.',
    );
  }

  Future<LocalDrivingLicenseApplicationModel>
  getLocalDrivingLicenseApplicationInfoByApplicationID({
    required int applicationId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          LocalDrivingLicenseApplicationTable.tableName,
          where: '${LocalDrivingLicenseApplicationTable.colApplicationId} = ?',
          whereArgs: [applicationId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'Local driving license application with Application ID $applicationId does not exist.',
          );
        }

        return LocalDrivingLicenseApplicationModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to get Local Application by Application ID.',
    );
  }

  Future<List<LocalDrivingLicenseApplicationItemModel>>
  getAllLocalDrivingLicenseApplications() {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          LocalDrivingLicenseApplicationViewTable.viewName,
          orderBy:
              '${LocalDrivingLicenseApplicationViewTable.colApplicationDate} DESC',
        );

        return result
            .map(LocalDrivingLicenseApplicationItemModel.fromMap)
            .toList();
      },
      fallbackMessage: 'Failed to fetch all local driving license applications.',
    );
  }

  Future<List<LicenseClassModel>> getAllLicenseClasses() {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(LicenseClassTable.tableName);
        return result.map(LicenseClassModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to fetch license classes.',
    );
  }

  Future<int> getInfoLicenseClassByName({
    required String nameLicenseClass,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          LicenseClassTable.tableName,
          columns: [LicenseClassTable.colId],
          where: '${LicenseClassTable.colName} = ?',
          whereArgs: [nameLicenseClass],
          limit: 1,
        );

        final id = result.firstOrNull?[LicenseClassTable.colId];
        if (id is! int) {
          throw RecordNotFoundException(
            'License class "$nameLicenseClass" does not exist.',
          );
        }

        return id;
      },
      fallbackMessage: 'Failed to get license class ID by name.',
    );
  }

  Future<LicenseClassModel> getLicenseClassByLicenseClassID({
    required int licenseClassId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          LicenseClassTable.tableName,
          where: '${LicenseClassTable.colId} = ?',
          whereArgs: [licenseClassId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'License class ID $licenseClassId does not exist.',
          );
        }

        return LicenseClassModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to get License Class info.',
    );
  }

  Future<int> addNewLocalDrivingLicenseApplication({
    required LocalDrivingLicenseApplicationModel
    localDrivingLicenseApplicationModel,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        return db.insert(
          LocalDrivingLicenseApplicationTable.tableName,
          localDrivingLicenseApplicationModel.toMap(),
        );
      },
      fallbackMessage:
          'Failed to insert new local driving license application.',
    );
  }

  Future<bool> updateLocalDrivingLicenseApplication({
    required LocalDrivingLicenseApplicationModel
    localDrivingLicenseApplicationModel,
  }) {
    return _guard(
      () async {
        final appId = localDrivingLicenseApplicationModel.localDrLiAppId;
        if (appId == null) {
          throw const DatabaseQueryException(
            'Cannot update application without localDrLiAppId.',
          );
        }

        final db = await appDatabase.database;
        final rowsUpdated = await db.update(
          LocalDrivingLicenseApplicationTable.tableName,
          localDrivingLicenseApplicationModel.toMap(),
          where: '${LocalDrivingLicenseApplicationTable.colId} = ?',
          whereArgs: [appId],
        );

        if (rowsUpdated == 0) {
          throw RecordNotFoundException(
            'No application found with ID $appId to update.',
          );
        }

        return true;
      },
      fallbackMessage:
          'Failed to update local driving license application.',
    );
  }

  Future<bool> deleteLocalDrivingLicenseApplication({
    required int localDrLiAppId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final rowsDeleted = await db.delete(
          LocalDrivingLicenseApplicationTable.tableName,
          where: '${LocalDrivingLicenseApplicationTable.colId} = ?',
          whereArgs: [localDrLiAppId],
        );
        return rowsDeleted > 0;
      },
      fallbackMessage:
          'Failed to delete application with ID $localDrLiAppId.',
    );
  }

  Future<int> createLocalDrivingLicenseApplicationAndApplications({
    required ApplicationModel applicationModel,
    required int licenseClassId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        return db.transaction<int>((txn) async {
          final applicationId = await txn.insert(
            ApplicationTable.tableName,
            applicationModel.toMap(),
          );

          return txn.insert(
            LocalDrivingLicenseApplicationTable.tableName,
            {
              LocalDrivingLicenseApplicationTable.colApplicationId: applicationId,
              LocalDrivingLicenseApplicationTable.colLicenseClassId:
                  licenseClassId,
            },
          );
        });
      },
      fallbackMessage:
          'Transaction failed while creating driving application.',
    );
  }

  Future<bool> updateLocalDrivingLicenseApplicationAndApplications({
    required ApplicationModel applicationModel,
    required int localDLApplicationId,
    required int licenseClassId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        return db.transaction<bool>((txn) async {
          final appRowsUpdated = await txn.update(
            ApplicationTable.tableName,
            applicationModel.toMap(),
            where: '${ApplicationTable.colId} = ?',
            whereArgs: [applicationModel.applicationId],
          );

          final localAppRowsUpdated = await txn.update(
            LocalDrivingLicenseApplicationTable.tableName,
            {
              LocalDrivingLicenseApplicationTable.colLicenseClassId:
                  licenseClassId,
            },
            where: '${LocalDrivingLicenseApplicationTable.colId} = ?',
            whereArgs: [localDLApplicationId],
          );

          return appRowsUpdated > 0 && localAppRowsUpdated > 0;
        });
      },
      fallbackMessage:
          'Failed to update local driving license application.',
    );
  }

  Future<bool> deleteLocalDrLiApplicationAndApplication({
    required int localDLApplicationId,
    required int applicationId,
  }) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        return db.transaction<bool>((txn) async {
          await txn.delete(
            LocalDrivingLicenseApplicationTable.tableName,
            where: '${LocalDrivingLicenseApplicationTable.colId} = ?',
            whereArgs: [localDLApplicationId],
          );

          final rowsDeleted = await txn.delete(
            ApplicationTable.tableName,
            where: '${ApplicationTable.colId} = ?',
            whereArgs: [applicationId],
          );

          return rowsDeleted > 0;
        });
      },
      fallbackMessage:
          'Cannot delete application because it is referenced by other records or tests.',
    );
  }
}