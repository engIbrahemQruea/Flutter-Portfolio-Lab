import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointments_table.dart';
import 'package:dvld/features/tests/tests_core/data/data_sources/test_local_data_source.dart';
import 'package:dvld/features/tests/tests_core/data/data_sources/test_query.dart';
import 'package:dvld/features/tests/tests_core/data/data_sources/test_table.dart';
import 'package:dvld/features/tests/tests_core/data/models/test_model.dart';
import 'package:sqflite/sqflite.dart';

class TestLocalDataSourceImpl implements TestLocalDataSource {
  const TestLocalDataSourceImpl(this._appDatabase);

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
  Future<int> addNewTest({required TestModel testModel}) {
    return _guard(() async {
      final db = await _appDatabase.database;

      return db.transaction<int>((txn) async {
        final newTestId = await txn.insert(
          TestTable.tableName,
          testModel.toMap(),
        );

        await txn.update(
          TestAppointmentsTable.tableName,
          {TestAppointmentsTable.colIsLocked: 1},
          where: '${TestAppointmentsTable.colTestAppointmentID} = ?',
          whereArgs: [testModel.testAppointmentId],
        );

        return newTestId;
      });
    }, fallbackMessage: 'Failed to add new test and lock appointment.');
  }

  @override
  Future<List<TestModel>> getAllTests() {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.query(TestTable.tableName);
      return result.map(TestModel.fromMap).toList();
    }, fallbackMessage: 'Failed to load all tests.');
  }

  @override
  Future<TestModel> getLastTestByPersonIDAndTestTypeIDAndLicenseClassID({
    required int personID,
    required int testTypeID,
    required int licenseClassID,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(
          TestQuery.getLastTestByPersonAndLicenseClassQuery,
          [personID, licenseClassID, testTypeID],
        );

        final firstRow = result.firstOrNull;
        if (firstRow == null) {
          throw const RecordNotFoundException(
            'Test not found for the given person, test type, and license class.',
          );
        }

        return TestModel.fromMap(firstRow);
      },
      fallbackMessage:
          'Failed to get last test by person ID, test type ID, and license class ID.',
    );
  }

  @override
  Future<int> getPassedTestsCountByLocalDLApplicationID({
    required int localDLApplicationID,
  }) {
    return _guard(
      () async {
        final db = await _appDatabase.database;
        final result = await db.rawQuery(TestQuery.getPassedTestCountQuery, [
          localDLApplicationID,
        ]);
        return Sqflite.firstIntValue(result) ?? 0;
      },
      fallbackMessage:
          'Failed to get passed tests count by local DL application ID.',
    );
  }

  @override
  Future<TestModel> getTestInfoByID({required int testID}) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.query(
        TestTable.tableName,
        where: '${TestTable.colId} = ?',
        whereArgs: [testID],
        limit: 1,
      );

      final firstRow = result.firstOrNull;
      if (firstRow == null) {
        throw const RecordNotFoundException(
          'Test with the given ID not found.',
        );
      }

      return TestModel.fromMap(firstRow);
    }, fallbackMessage: 'Failed to get test info by ID.');
  }

  @override
  Future<int> getTestIDByTestAppointmentID({required int testAppointmentID}) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.query(
        TestTable.tableName,
        columns: [TestTable.colId],
        where: '${TestTable.colAppointmentId} = ?',
        whereArgs: [testAppointmentID],
        limit: 1,
      );

      final id = result.firstOrNull?[TestTable.colId];
      if (id is! int) {
        throw const RecordNotFoundException(
          'Test ID not found for the given test appointment ID.',
        );
      }

      return id;
    }, fallbackMessage: 'Failed to get test ID by test appointment ID.');
  }

  @override
  Future<int> getTotalTrialsPerTest({
    required int testID,
    required int localDLApplicationID,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.rawQuery(TestQuery.getTotalTrialsPerTestQuery, [
        localDLApplicationID,
        testID,
      ]);
      return Sqflite.firstIntValue(result) ?? 0;
    }, fallbackMessage: 'Failed to get total trials per test.');
  }

  @override
  Future<bool> doesPassTestType({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.rawQuery(TestQuery.doesPassTestTypeQuery, [
        localDLApplicationID,
        testTypeID,
      ]);

      final firstRow = result.firstOrNull;
      if (firstRow == null) return false;
      return (firstRow[TestTable.colResult] as int?) == 1;
    }, fallbackMessage: 'Failed to check if test type is passed.');
  }

  @override
  Future<bool> doesAttendTestType({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return _guard(() async {
      final db = await _appDatabase.database;
      final result = await db.rawQuery(TestQuery.doesAttendTestTypeQuery, [
        localDLApplicationID,
        testTypeID,
      ]);

      return result.isNotEmpty;
    }, fallbackMessage: 'Failed to check if test type was attended.');
  }

  @override
  Future<bool> updateTest({required TestModel testModel}) {
    return _guard(() async {
      if (testModel.testID == null) {
        throw const DatabaseQueryException(
          'Cannot update test without testID.',
        );
      }

      final db = await _appDatabase.database;
      final updatedRows = await db.update(
        TestTable.tableName,
        testModel.toMap(),
        where: '${TestTable.colId} = ?',
        whereArgs: [testModel.testID],
      );
      return updatedRows > 0;
    }, fallbackMessage: 'Failed to update test in database.');
  }
}
