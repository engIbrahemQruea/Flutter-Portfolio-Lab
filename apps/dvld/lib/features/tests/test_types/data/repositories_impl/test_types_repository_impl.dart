import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/tests/test_types/data/index_data_test_type.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';

/// Concrete implementation of [TestTypesRepository].
///
/// Add dependencies only when this feature actually needs external I/O
/// or integration points, then register the binding in your DI setup.
class TestTypesRepositoryImpl implements TestTypesRepository {
  const TestTypesRepositoryImpl(this._testTypeLocalDataSource);

  final TestTypeLocalDataSource _testTypeLocalDataSource;

  @override
  Future<Either<Failure, int>> addNewTestType({
    required TestTypeEntity testTypeEntity,
  }) {
    return RepositoryGuard.run(() async {
      final testTypeModel = TestTypeModel.fromEntity(testTypeEntity);
      return _testTypeLocalDataSource.addNewTestType(
        testTypeModel: testTypeModel,
      );
    });
  }

  @override
  Future<Either<Failure, List<TestTypeEntity>>> getAllTestTypes() {
    return RepositoryGuard.run(() async {
      final testTypeModels = await _testTypeLocalDataSource.getAllTestTypes();
      return testTypeModels.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, TestTypeEntity>> getTestTypeInfoByID({
    required int testType,
  }) {
    return RepositoryGuard.run(() async {
      final testTypeModel = await _testTypeLocalDataSource.getTestTypeById(
        testTypeId: testType,
      );
      return testTypeModel.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> updateTestType({
    required TestTypeEntity testTypeEntity,
  }) {
    return RepositoryGuard.run(() async {
      final testTypeInput = TestTypeModel.fromEntity(testTypeEntity);
      return _testTypeLocalDataSource.updateTestType(
        testTypeModel: testTypeInput,
      );
    });
  }
}
