import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/tests/tests_core/data/data_sources/test_local_data_source.dart';
import 'package:dvld/features/tests/tests_core/data/models/test_model.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';

class TestRepositoryImpl implements TestRepository {
  const TestRepositoryImpl(this._testLocalDataSource);

  final TestLocalDataSource _testLocalDataSource;

  @override
  Future<Either<Failure, int>> addNewTest({
    required TestEntity testEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = TestModel.fromEntity(testEntity);
      return _testLocalDataSource.addNewTest(testModel: model);
    });
  }

  @override
  Future<Either<Failure, List<TestEntity>>> getAllTests() {
    return RepositoryGuard.run(() async {
      final models = await _testLocalDataSource.getAllTests();
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, int>> getTestIDByTestAppointmentID({
    required int testAppointmentID,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource.getTestIDByTestAppointmentID(
        testAppointmentID: testAppointmentID,
      );
    });
  }

  @override
  Future<Either<Failure, TestEntity>>
  getLastTestByPersonIDAndTestTypeIDAndLicenseClassID({
    required int personID,
    required int testTypeID,
    required int licenseClassID,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _testLocalDataSource
          .getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
            personID: personID,
            testTypeID: testTypeID,
            licenseClassID: licenseClassID,
          );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, int>> getPassedTestsCountByLocalDLApplicationID({
    required int localDLApplicationID,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource
          .getPassedTestsCountByLocalDLApplicationID(
            localDLApplicationID: localDLApplicationID,
          );
    });
  }

  @override
  Future<Either<Failure, TestEntity>> getTestInfoByID({
    required int testID,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _testLocalDataSource.getTestInfoByID(testID: testID);
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, int>> getTotalTrialsPerTest({
    required int testID,
    required int localDLApplicationID,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource.getTotalTrialsPerTest(
        testID: testID,
        localDLApplicationID: localDLApplicationID,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> doesPassTestType({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource.doesPassTestType(
        localDLApplicationID: localDLApplicationID,
        testTypeID: testTypeID,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> doesAttendTestType({
    required int localDLApplicationID,
    required int testTypeID,
  }) {
    return RepositoryGuard.run(() async {
      return _testLocalDataSource.doesAttendTestType(
        localDLApplicationID: localDLApplicationID,
        testTypeID: testTypeID,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> updateTest({
    required TestEntity testEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = TestModel.fromEntity(testEntity);
      return _testLocalDataSource.updateTest(testModel: model);
    });
  }
}