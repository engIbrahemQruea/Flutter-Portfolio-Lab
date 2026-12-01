import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_query.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_table.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_view_table.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/detain_licenses_model.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/read_model/detain_license_item_model.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_param.dart';

class DetainLicensesLocalDataSource {
  const DetainLicensesLocalDataSource(this._appDatabase);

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

  Future<int> addNewDetainLicense({
    required DetainedLicensesModel detainLicensesModel,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        return db.insert(
          DetainedLicensesTable.tableName,
          detainLicensesModel.toMap(),
        );
      },
      fallbackMessage: 'Failed to add new detain license.',
    );
  }

  Future<bool> updateDetainLicense({
    required DetainedLicensesModel detainLicensesModel,
  }) {
    return _guard(
      () async {
        final id = detainLicensesModel.detainLicenseID;
        if (id == null) {
          throw const DatabaseQueryException(
            'Cannot update detain license without detainLicenseID.',
          );
        }

        final db = await _appDatabase.database;
        final rowsAffected = await db.update(
          DetainedLicensesTable.tableName,
          detainLicensesModel.toMap(),
          where: '${DetainedLicensesTable.colDetainID} = ?',
          whereArgs: [id],
        );
        return rowsAffected > 0;
      },
      fallbackMessage: 'Failed to update detain license.',
    );
  }

  Future<List<DetainLicenseItemModel>> getAllDetainLicenses() {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final results = await db.query(
          DetainedLicensesView.viewName,
          orderBy:
              '${DetainedLicensesView.colIsReleased} DESC, ${DetainedLicensesView.colDetainID} DESC',
        );

        return results.map(DetainLicenseItemModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to fetch all detain licenses.',
    );
  }

  Future<DetainedLicensesModel> getDetainLicenseInfoByDetainId({
    required int detainLicenseId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          DetainedLicensesTable.tableName,
          where: '${DetainedLicensesTable.colDetainID} = ?',
          whereArgs: [detainLicenseId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'Detain license with ID $detainLicenseId not found.',
          );
        }

        return DetainedLicensesModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to get detain license by ID.',
    );
  }

  Future<DetainedLicensesModel> getDetainLicenseInfoByLicenseId({
    required int licenseId,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.query(
          DetainedLicensesTable.tableName,
          where: '${DetainedLicensesTable.colLicenseID} = ?',
          whereArgs: [licenseId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'Detain license with License ID $licenseId not found.',
          );
        }

        return DetainedLicensesModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to get detain license by License ID.',
    );
  }

  Future<bool> releaseDetainLicense({
    required DetainLicenseParam detainLicenseParam,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final rowsAffected = await db.rawUpdate(
          DetainLicensesQuery.releaseDetainLicenseQuery,
          [
            detainLicenseParam.releaseDate,
            detainLicenseParam.releasedByUserId,
            detainLicenseParam.releaseApplicationID,
            detainLicenseParam.detainId,
          ],
        );
        return rowsAffected > 0;
      },
      fallbackMessage: 'Failed to release detain license.',
    );
  }

  Future<bool> isLicenseDetained({required int licenseId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(
          DetainLicensesQuery.isLicenseDetainedQuery,
          [licenseId],
        );

        final value = result.firstOrNull?['IsDetained'];
        return switch (value) {
          1 || true => true,
          _ => false,
        };
      },
      fallbackMessage: 'Failed to check if license is detained.',
    );
  }
}