import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/data/data_sources/test_type_table.dart';
import 'package:dvld/features/tests/test_types/data/models/test_type_model.dart';

class TestTypeLocalDataSource {
  TestTypeLocalDataSource({required this.appDatabase});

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

  Future<List<TestTypeModel>> getAllTestTypes() {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(TestTypeTable.tableName);
        return result.map(TestTypeModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to load test types.',
    );
  }

  Future<TestTypeModel> getTestTypeById({required int testTypeId}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          TestTypeTable.tableName,
          where: '${TestTypeTable.colId} = ?',
          whereArgs: [testTypeId],
          limit: 1,
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw const RecordNotFoundException(
            'Test type with the given ID does not exist.',
          );
        }

        return TestTypeModel.fromMap(firstRow);
      },
      fallbackMessage: 'Failed to fetch test type by ID.',
    );
  }

  Future<int> addNewTestType({required TestTypeModel testTypeModel}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        return db.insert(
          TestTypeTable.tableName,
          testTypeModel.toMap(),
        );
      },
      fallbackMessage: 'Failed to add new test type in database.',
    );
  }

  Future<bool> updateTestType({required TestTypeModel testTypeModel}) {
    return _guard(
      () async {
        final id = testTypeModel.testTypeId;
        if (id == null) {
          throw const DatabaseQueryException(
            'Cannot update test type without testTypeId.',
          );
        }

        final db = await appDatabase.database;
        final updatedRows = await db.update(
          TestTypeTable.tableName,
          testTypeModel.toMap(),
          where: '${TestTypeTable.colId} = ?',
          whereArgs: [id],
        );

        if (updatedRows == 0) {
          throw const RecordNotFoundException(
            'Test type not found to update data.',
          );
        }

        return true;
      },
      fallbackMessage: 'Failed to update test type.',
    );
  }
}