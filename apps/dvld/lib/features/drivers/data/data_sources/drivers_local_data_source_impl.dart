import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_item_table.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_local_data_source.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_table.dart';
import 'package:dvld/features/drivers/data/models/driver_model.dart';
import 'package:dvld/features/drivers/data/models/read_model/drivers_item_model.dart';

class DriversLocalDataSourceImpl implements DriversLocalDataSource {
  const DriversLocalDataSourceImpl(this._appDatabase);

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
  Future<int> addNewDriver({required DriverModel driverModel}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        return db.insert(DriversTable.tableName, driverModel.toMap());
      },
      fallbackMessage: 'Failed to add new driver.',
    );
  }

  @override
  Future<List<DriversItemModel>> fetchAllDrivers() {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final results = await db.query(
          DriversView.viewName,
          orderBy: '${DriversView.colFullName} DESC',
        );

        return results.map(DriversItemModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to fetch all drivers.',
    );
  }

  @override
  Future<DriverModel> fetchDriverInfoById({required int driverId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final results = await db.query(
          DriversTable.tableName,
          where: '${DriversTable.colDriverID} = ?',
          whereArgs: [driverId],
          limit: 1,
        );

        final firstRow = results.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException('Driver not found with ID: $driverId');
        }

        return DriverModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to fetch driver info by ID.',
    );
  }

  @override
  Future<DriverModel> fetchDriverInfoByPersonId({required int personId}) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final results = await db.query(
          DriversTable.tableName,
          where: '${DriversTable.colPersonID} = ?',
          whereArgs: [personId],
          limit: 1,
        );

        final firstRow = results.firstOrNull;
        if (firstRow == null) {
          throw RecordNotFoundException(
            'Driver not found with Person ID: $personId',
          );
        }

        return DriverModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to fetch driver info by Person ID.',
    );
  }

  @override
  Future<bool> updateDriver({required DriverModel driverModel}) {
    return _guard(
      () async {
        final id = driverModel.driverID;
        if (id == null) {
          throw const DatabaseQueryException(
            'Cannot update driver without driverID.',
          );
        }

        final db = await _appDatabase.database;
        final rowsAffected = await db.update(
          DriversTable.tableName,
          driverModel.toMap(),
          where: '${DriversTable.colDriverID} = ?',
          whereArgs: [id],
        );
        return rowsAffected > 0;
      },
      fallbackMessage: 'Failed to update driver.',
    );
  }
}