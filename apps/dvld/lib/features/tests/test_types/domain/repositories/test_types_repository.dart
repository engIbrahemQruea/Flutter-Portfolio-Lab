import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';

/// Abstract repository contract for the `test_types` feature.
abstract class TestTypesRepository {
  Future<Either<Failure, TestTypeEntity>> getTestTypeInfoByID({
    required int testType,
  });

  Future<Either<Failure, List<TestTypeEntity>>> getAllTestTypes();

  Future<Either<Failure, int>> addNewTestType({
    required TestTypeEntity testTypeEntity,
  });

  Future<Either<Failure, bool>> updateTestType({
    required TestTypeEntity testTypeEntity,
  });
}
