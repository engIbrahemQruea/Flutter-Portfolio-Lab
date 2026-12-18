import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_passed_test_count_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late GetPassedTestCountUseCase useCase;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = GetPassedTestCountUseCase(mockRepo);
  });

  group('GetPassedTestCountUseCase', () {
    test('success', () async {
      when(() => mockRepo.getPassedTestsCountByLocalDLApplicationID(
            localDLApplicationID: 1,
          ))
          .thenAnswer((_) async => const Right<Failure, int>(5));
      final result = await useCase(1);
      expect(result, const Right<Failure, int>(5));
      verify(() => mockRepo.getPassedTestsCountByLocalDLApplicationID(
            localDLApplicationID: 1,
          )).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getPassedTestsCountByLocalDLApplicationID(
            localDLApplicationID: 1,
          ))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.getPassedTestsCountByLocalDLApplicationID(
            localDLApplicationID: 1,
          )).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}