import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_test_info_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late GetTestInfoByIdUseCase useCase;
  late TestEntity entity;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = GetTestInfoByIdUseCase(mockRepo);
    entity = TestEntity(
      testID: 1,
      testAppointmentId: 2,
      testResult: TestResult.pass,
      notes: 'Test notes',
      createdByUserId: 1,
    );
  });

  group('GetTestInfoByIdUseCase', () {
    test('success', () async {
      when(() => mockRepo.getTestInfoByID(testID: 1))
          .thenAnswer((_) async => Right<Failure, TestEntity>(entity));
      final result = await useCase(1);
      expect(result, Right<Failure, TestEntity>(entity));
      verify(() => mockRepo.getTestInfoByID(testID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getTestInfoByID(testID: 1))
          .thenAnswer((_) async => const Left<Failure, TestEntity>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, TestEntity>(failure));
      verify(() => mockRepo.getTestInfoByID(testID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
