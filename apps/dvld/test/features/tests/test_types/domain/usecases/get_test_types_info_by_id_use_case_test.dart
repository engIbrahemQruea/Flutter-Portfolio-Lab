import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/get_test_types_info_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestTypesRepo extends Mock implements TestTypesRepository {}

void main() {
  late MockTestTypesRepo mockRepo;
  late GetTestTypesInfoByIDUseCase useCase;
  late TestTypeEntity entity;

  setUp(() {
    mockRepo = MockTestTypesRepo();
    useCase = GetTestTypesInfoByIDUseCase(mockRepo);
    entity = TestTypeEntity(
      testTypeId: 1,
      testTypeTitle: 'Vision Test',
      testTypeDescription: 'Vision screening test',
      testTypeFees: 10.0,
    );
  });

  group('GetTestTypesInfoByIDUseCase', () {
    test('success', () async {
      when(() => mockRepo.getTestTypeInfoByID(testType: 1))
          .thenAnswer((_) async => Right<Failure, TestTypeEntity>(entity));
      final result = await useCase(1);
      expect(result, Right<Failure, TestTypeEntity>(entity));
      verify(() => mockRepo.getTestTypeInfoByID(testType: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getTestTypeInfoByID(testType: 1))
          .thenAnswer((_) async => const Left<Failure, TestTypeEntity>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, TestTypeEntity>(failure));
      verify(() => mockRepo.getTestTypeInfoByID(testType: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}