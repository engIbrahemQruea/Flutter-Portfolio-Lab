import 'package:dartz/dartz.dart';
import 'package:dvld/core/base_use_case/base_use_case_tow.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/index_tests_core.dart';

class AddNewTestUseCase extends BaseUseCase<int, TestEntity> {
  AddNewTestUseCase(this._testRepository);
  final TestRepository _testRepository;
  @override
  Future<Either<Failure, int>> call(TestEntity testEntity) async {
    return await _testRepository.addNewTest(testEntity: testEntity);
  }
}
