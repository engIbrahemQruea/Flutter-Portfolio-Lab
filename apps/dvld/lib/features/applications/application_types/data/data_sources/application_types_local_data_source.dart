import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/data/data_sources/application_type_table.dart';
import 'package:dvld/features/applications/application_types/data/models/application_type_model.dart';

class ApplicationTypesLocalDataSource {
  const ApplicationTypesLocalDataSource({required this.appDatabase});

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

  Future<ApplicationTypeModel> getApplicationTypeById({
    required int applicationTypeId,
  }) {
    return _guard(() async {
      final db = await appDatabase.database;
      final result = await db.query(
        ApplicationTypeTable.tableName,
        where: '${ApplicationTypeTable.colId} = ?',
        whereArgs: [applicationTypeId],
        limit: 1,
      );

      final firstRow = result.firstOrNull;
      if (firstRow == null) {
        throw RecordNotFoundException(
          'Application type with ID $applicationTypeId does not exist.',
        );
      }

      return ApplicationTypeModel.fromMap(firstRow);
    }, fallbackMessage: 'Failed to get application type by ID.');
  }

  Future<List<ApplicationTypeModel>> getAllApplicationTypes() {
    return _guard(() async {
      final db = await appDatabase.database;
      final result = await db.query(ApplicationTypeTable.tableName);
      return result.map(ApplicationTypeModel.fromMap).toList();
    }, fallbackMessage: 'Failed to get all application types.');
  }

  Future<int> addNewApplicationType({
    required ApplicationTypeModel applicationTypeModel,
  }) {
    return _guard(() async {
      final db = await appDatabase.database;
      return db.insert(
        ApplicationTypeTable.tableName,
        applicationTypeModel.toMap(),
      );
    }, fallbackMessage: 'Failed to add new application type in database.');
  }

  Future<bool> updateApplicationType({
    required ApplicationTypeModel applicationTypeModel,
  }) {
    return _guard(() async {
      final id = applicationTypeModel.applicationTypeId;
      if (id == null) {
        throw const DatabaseQueryException(
          'Cannot update application type without applicationTypeId.',
        );
      }

      final db = await appDatabase.database;
      final rowsUpdated = await db.update(
        ApplicationTypeTable.tableName,
        applicationTypeModel.toMap(),
        where: '${ApplicationTypeTable.colId} = ?',
        whereArgs: [id],
      );

      if (rowsUpdated == 0) {
        throw RecordNotFoundException(
          'Application type with ID $id not found to update.',
        );
      }

      return true;
    }, fallbackMessage: 'Failed to update application type.');
  }
}
