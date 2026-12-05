import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointment_local_data_source.dart';
import 'package:dvld/features/tests/test_appointments/data/models/test_appointment_model.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/param/create_schedule_and_retake_test_application_param.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/read_entities/test_appointment_item_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/index_domain_test_appointments.dart';

/// Concrete implementation of [TestAppointmentsRepository].
///
/// Add dependencies only when this feature actually needs external I/O
/// or integration points, then register the binding in your DI setup.
class TestAppointmentsRepositoryImpl implements TestAppointmentsRepository {
  const TestAppointmentsRepositoryImpl(this._testLocalDataSource);

  final TestAppointmentLocalDataSource _testLocalDataSource;

  @override
  Future<Either<Failure, int>> addNewTestAppointment({
    required TestAppointmentEntity testAppointmentEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = TestAppointmentModel.fromEntity(testAppointmentEntity);
      return _testLocalDataSource.addNewTestAppointment(
        testAppointmentModel: model,
      );
    });
  }

  @override
  Future<Either<Failure, TestAppointmentEntity>> getLastTestAppointment({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _testLocalDataSource.getLastTestAppointment(
        localDLApplicationID: localDLApplicationID,
        testTypeID: testTypeID,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, TestAppointmentEntity>> getTestAppointmentInfoByID({
    required int testAppointmentID,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _testLocalDataSource.getTestAppointmentInfoByID(
        testAppointmentID: testAppointmentID,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, List<TestAppointmentItemEntity>>>
  getAllTestAppointments() {
    return RepositoryGuard.run(() async {
      final models = await _testLocalDataSource.getAllTestAppointments();
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<TestAppointmentEntity>>>
  getApplicationTestAppointmentsPerTestType({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return RepositoryGuard.run(() async {
      final models = await _testLocalDataSource
          .getApplicationTestAppointmentsPerTestType(
            localDLApplicationID: localDLApplicationID,
            testTypeID: testTypeID,
          );
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, bool>> isThereAnActiveScheduledTest({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource.isThereAnActiveScheduledTest(
        localDLApplicationID: localDLApplicationID,
        testTypeID: testTypeID,
      );
    });
  }

  @override
  Future<Either<Failure, int>> updateTestAppointment({
    required TestAppointmentEntity testAppointmentEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = TestAppointmentModel.fromEntity(testAppointmentEntity);
      return _testLocalDataSource.updateTestAppointment(
        testAppointmentModel: model,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> updateSpecialTestAppointment({
    required int testAppointmentID,
    required int currentUserId,
    required DateTime date,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource.updateSpecialTestAppointment(
        testAppointmentID: testAppointmentID,
        currentUserId: currentUserId,
        date: date,
      );
    });
  }

  @override
  Future<Either<Failure, int>>
  createScheduleAndRetakeApplicationTestAppointment({
    required CreateScheduleAndRetakeTestApplicationParams
    createScAndReTestAppParams,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource
          .createScheduleAndRetakeApplicationTestAppointment(
            createdTestAppParams: createScAndReTestAppParams,
          );
    });
  }
}
