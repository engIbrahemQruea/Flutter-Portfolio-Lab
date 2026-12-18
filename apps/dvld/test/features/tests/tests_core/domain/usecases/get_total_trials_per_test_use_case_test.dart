import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_total_trials_per_test_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late GetTotalTrialsPerTestUseCase useCase;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = GetTotalTrialsPerTestUseCase(testRepository: mockRepo);
  });

  group('GetTotalTrialsPerTestUseCase', () {
    test('success', () async {
      when(() => mockRepo.getTotalTrialsPerTest(
            testID: 1,
            localDLApplicationID: 2,
          ))
          .thenAnswer((_) async => const Right<Failure, int>(3));
      final result = await useCase((testID: 1, localDLApplicationID: 2));
      expect(result, const Right<Failure, int>(3));
      verify(() => mockRepo.getTotalTrialsPerTest(
            testID: 1,
            localDLApplicationID: 2,
          )).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getTotalTrialsPerTest(
            testID: 1,
            localDLApplicationID: 2,
          ))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase((testID: 1, localDLApplicationID: 2));
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.getTotalTrialsPerTest(
            testID: 1,
            localDLApplicationID: 2,
          )).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}