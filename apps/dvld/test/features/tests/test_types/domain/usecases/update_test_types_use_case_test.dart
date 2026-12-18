import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/update_test_types_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestTypesRepo extends Mock implements TestTypesRepository {}

void main() {
  late MockTestTypesRepo mockRepo;
  late UpdateTestTypesUseCase useCase;
  late TestTypeEntity entity;

  setUp(() {
    mockRepo = MockTestTypesRepo();
    useCase = UpdateTestTypesUseCase(mockRepo);
    entity = TestTypeEntity(
      testTypeId: 1,
      testTypeTitle: 'Vision Test',
      testTypeDescription: 'Vision screening test',
      testTypeFees: 10.0,
    );
  });

  group('UpdateTestTypesUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateTestType(testTypeEntity: entity))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(entity);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateTestType(testTypeEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateTestType(testTypeEntity: entity))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(entity);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateTestType(testTypeEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}