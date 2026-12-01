import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_table.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointment_local_data_source.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointment_query.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointments_table.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointments_view_table.dart';
import 'package:dvld/features/tests/test_appointments/data/models/read_model/test_appointment_item_model.dart';
import 'package:dvld/features/tests/test_appointments/data/models/test_appointment_model.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/param/create_schedule_and_retake_test_application_param.dart';

class TestAppointmentLocalDataSourceImpl
    implements TestAppointmentLocalDataSource {
  const TestAppointmentLocalDataSourceImpl(this._database);

  final AppDatabase _database;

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
  Future<int> addNewTestAppointment({
    required TestAppointmentModel testAppointmentModel,
  }) {
    return _guard(() async {
      final db = await _database.database;
      return db.insert(
        TestAppointmentsTable.tableName,
        testAppointmentModel.toMap(),
      );
    }, fallbackMessage: 'Failed to add new test appointment.');
  }

  @override
  Future<List<TestAppointmentItemModel>> getAllTestAppointments() {
    return _guard(() async {
      final db = await _database.database;
      final results = await db.query(
        TestAppointmentsViewTable.viewName,
        orderBy: '${TestAppointmentsViewTable.colAppointmentDate} DESC',
      );

      return results.map(TestAppointmentItemModel.fromMap).toList();
    }, fallbackMessage: 'Failed to fetch all test appointments.');
  }

  @override
  Future<List<TestAppointmentModel>> getApplicationTestAppointmentsPerTestType({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return _guard(
      () async {
        final db = await _database.database;
        final results = await db.query(
          TestAppointmentsTable.tableName,
          where:
              '${TestAppointmentsTable.colLocalDrivingLicenseApplicationID} = ? AND ${TestAppointmentsTable.colTestTypeID} = ?',
          whereArgs: [localDLApplicationID, testTypeID],
          orderBy: '${TestAppointmentsTable.colTestAppointmentID} DESC',
        );

        return results.map(TestAppointmentModel.fromMap).toList();
      },
      fallbackMessage:
          'Failed to fetch application test appointments per test type.',
    );
  }

  @override
  Future<TestAppointmentModel> getLastTestAppointment({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return _guard(() async {
      final db = await _database.database;
      final results = await db.query(
        TestAppointmentsTable.tableName,
        where:
            '${TestAppointmentsTable.colLocalDrivingLicenseApplicationID} = ? AND ${TestAppointmentsTable.colTestTypeID} = ?',
        whereArgs: [localDLApplicationID, testTypeID],
        orderBy: '${TestAppointmentsTable.colTestAppointmentID} DESC',
        limit: 1,
      );

      final firstRow = results.firstOrNull;
      if (firstRow == null) {
        throw const RecordNotFoundException('No test appointment found.');
      }

      return TestAppointmentModel.fromMap(firstRow);
    }, fallbackMessage: 'Failed to fetch last test appointment.');
  }

  @override
  Future<bool> isThereAnActiveScheduledTest({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return _guard(
      () async {
        final db = await _database.database;
        final result = await db.rawQuery(
          TestAppointmentQuery.isThereAnActiveScheduledTestQuery,
          [localDLApplicationID, testTypeID],
        );

        return result.isNotEmpty;
      },
      fallbackMessage: 'Failed to check if there is an active scheduled test.',
    );
  }

  @override
  Future<TestAppointmentModel> getTestAppointmentInfoByID({
    required int testAppointmentID,
  }) {
    return _guard(() async {
      final db = await _database.database;
      final results = await db.query(
        TestAppointmentsTable.tableName,
        where: '${TestAppointmentsTable.colTestAppointmentID} = ?',
        whereArgs: [testAppointmentID],
        limit: 1,
      );

      final firstRow = results.firstOrNull;
      if (firstRow == null) {
        throw const RecordNotFoundException(
          'Test appointment with the given ID not found.',
        );
      }

      return TestAppointmentModel.fromMap(firstRow);
    }, fallbackMessage: 'Failed to fetch test appointment info by ID.');
  }

  @override
  Future<int> updateTestAppointment({
    required TestAppointmentModel testAppointmentModel,
  }) {
    return _guard(() async {
      final db = await _database.database;
      return db.update(
        TestAppointmentsTable.tableName,
        testAppointmentModel.toMap(),
        where: '${TestAppointmentsTable.colTestAppointmentID} = ?',
        whereArgs: [testAppointmentModel.testAppointmentID],
      );
    }, fallbackMessage: 'Failed to update test appointment.');
  }

  @override
  Future<bool> updateSpecialTestAppointment({
    required int testAppointmentID,
    required int currentUserId,
    required DateTime date,
  }) {
    return _guard(() async {
      final db = await _database.database;
      final rowsAffected = await db.rawUpdate(
        TestAppointmentQuery.updateSpecialTestAppointmentQuery,
        [testAppointmentID, currentUserId, date.toIso8601String()],
      );

      return rowsAffected > 0;
    }, fallbackMessage: 'Failed to update special test appointment.');
  }

  @override
  Future<int> createScheduleAndRetakeApplicationTestAppointment({
    required CreateScheduleAndRetakeTestApplicationParams createdTestAppParams,
  }) {
    return _guard(
      () async {
        final db = await _database.database;

        return db.transaction<int>((txn) async {
          final now = DateTime.now();

          final applicationModel = ApplicationModel(
            applicantPersonId: createdTestAppParams.personID,
            applicationDate: now,
            applicationTypeId: EnumApplicationTypes.retakeTest.value,
            applicationStatus: ApplicationStatus.completed,
            lastStatusDate: now,
            paidFees: createdTestAppParams.paidFees,
            createdByUserId: createdTestAppParams.currentUserId,
          );

          final newApplicationID = await txn.insert(
            ApplicationTable.tableName,
            applicationModel.toMap(),
          );

          if (newApplicationID <= 0) {
            throw const DatabaseQueryException(
              'Failed to create retake application.',
            );
          }

          final testAppModel = TestAppointmentModel(
            appointmentDate: createdTestAppParams.selectedDate,
            paidFees: createdTestAppParams.testFees,
            isLocked: false,
            testTypeID: TestTypeId(createdTestAppParams.testTypeID),
            localDrLiApplicationID: LocalLicenseAppId(
              createdTestAppParams.localDLApplicationID,
            ),
            createdByUserID: UserId(createdTestAppParams.currentUserId),
            retakeTestApplicationID: RetakeTestApplicationId(newApplicationID),
          );

          final newTestAppID = await txn.insert(
            TestAppointmentsTable.tableName,
            testAppModel.toMap(),
          );

          if (newTestAppID <= 0) {
            throw const DatabaseQueryException(
              'Failed to create test appointment.',
            );
          }

          return newApplicationID;
        });
      },
      fallbackMessage:
          'Failed to create schedule and retake application test appointment.',
    );
  }
}
