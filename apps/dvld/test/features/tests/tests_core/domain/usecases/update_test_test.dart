import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/update_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late UpdateTest useCase;
  late TestEntity entity;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = UpdateTest(testRepository: mockRepo);
    entity = TestEntity(
      testID: 1,
      testAppointmentId: 2,
      testResult: TestResult.pass,
      notes: 'Test notes',
      createdByUserId: 1,
    );
  });

  group('UpdateTest', () {
    test('success', () async {
      when(() => mockRepo.updateTest(testEntity: entity))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(entity);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateTest(testEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateTest(testEntity: entity))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(entity);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateTest(testEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
