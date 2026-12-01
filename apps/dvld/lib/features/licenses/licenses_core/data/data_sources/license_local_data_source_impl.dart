import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_local_data_source.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_query.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_table.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_details_model.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';
import 'package:sqflite/sqflite.dart';

class LicenseLocalDataSourceImpl extends LicenseLocalDataSource {
  LicenseLocalDataSourceImpl(this._appDatabase);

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
  Future<int> addNewLicense({required LicenseModel licenseModel}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        return db.insert(LicenseTable.tableName, licenseModel.toMap());
      },
      fallbackMessage: 'Failed to add new license.',
    );
  }

  @override
  Future<bool> deactivateLicense({required int licenseId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final rowsAffected = await db.update(
          LicenseTable.tableName,
          {LicenseTable.colIsActive: 0},
          where: '${LicenseTable.colId} = ?',
          whereArgs: [licenseId],
        );
        return rowsAffected > 0;
      },
      fallbackMessage: 'Failed to deactivate license.',
    );
  }

  @override
  Future<int?> fetchActiveLicenseIDByPersonId({
    required int personId,
    required int licenseClassId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(
          LicenseQuery.isActiveLicenseIDByPersonIdQuery,
          [licenseClassId, personId],
        );
        return Sqflite.firstIntValue(result);
      },
      fallbackMessage: 'Failed to fetch active license ID.',
    );
  }

  @override
  Future<List<LicenseModel>> fetchAllLicenses() {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(LicenseTable.tableName);
        return result.map(LicenseModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to fetch all licenses.',
    );
  }

  @override
  Future<List<LicenseModel>> fetchDriverLicenseInfoByDriverId({
    required int driverId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(
          LicenseQuery.getActiveLicenseIDByDriverIdQuery,
          [driverId],
        );

        if (result.isEmpty) {
          throw RecordNotFoundException(
            'License not found for driver ID: $driverId',
          );
        }

        return result.map(LicenseModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to fetch license info by driver ID.',
    );
  }

  @override
  Future<LicenseModel> fetchLicenseInfoById({required int licenseId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          LicenseTable.tableName,
          where: '${LicenseTable.colId} = ?',
          whereArgs: [licenseId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException('License not found for ID: $licenseId');
        }

        return LicenseModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to fetch license info by ID.',
    );
  }

  @override
  Future<int?> fetchLicenseIdByLocalAppId(int localDLAppId) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(
          LicenseQuery.getLicenseIdByLocalDLApplicationIdQuery,
          [localDLAppId],
        );
        return Sqflite.firstIntValue(result);
      },
      fallbackMessage: 'Failed to fetch license ID by local app ID.',
    );
  }

  @override
  Future<LicenseDetailsModel> fetchLicenseDetailsInfoById({
    required int licenseId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(
          LicenseQuery.getLicenseInfoByIdQuery,
          [licenseId],
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException('License not found for ID: $licenseId');
        }

        return LicenseDetailsModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to fetch license details info by ID.',
    );
  }

  @override
  Future<bool> updateLicense({required LicenseModel licenseModel}) {
    return _guard(
      () async {
        final id = licenseModel.licenseID;
        if (id == null) {
          throw const DatabaseQueryException(
            'Cannot update license without licenseID.',
          );
        }

        final db = await _appDatabase.database;
        final rowsAffected = await db.update(
          LicenseTable.tableName,
          licenseModel.toMap(),
          where: '${LicenseTable.colId} = ?',
          whereArgs: [id],
        );
        return rowsAffected > 0;
      },
      fallbackMessage: 'Failed to update license.',
    );
  }
}