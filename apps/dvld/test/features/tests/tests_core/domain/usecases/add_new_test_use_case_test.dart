import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/add_new_test_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late AddNewTestUseCase useCase;
  late TestEntity entity;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = AddNewTestUseCase(mockRepo);
    entity = TestEntity(
      testAppointmentId: 1,
      testResult: TestResult.pass,
      createdByUserId: 1,
    );
  });

  group('AddNewTestUseCase', () {
    test('success', () async {
      when(() => mockRepo.addNewTest(testEntity: entity))
          .thenAnswer((_) async => const Right<Failure, int>(1));
      final result = await useCase(entity);
      expect(result, const Right<Failure, int>(1));
      verify(() => mockRepo.addNewTest(testEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.addNewTest(testEntity: entity))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(entity);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.addNewTest(testEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
