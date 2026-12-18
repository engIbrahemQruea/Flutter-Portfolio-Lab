import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_all_tests_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late GetAllTestsUseCase useCase;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = GetAllTestsUseCase(mockRepo);
  });

  group('GetAllTestsUseCase', () {
    test('success', () async {
      const list = <TestEntity>[];
      when(() => mockRepo.getAllTests())
          .thenAnswer((_) async => const Right<Failure, List<TestEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<TestEntity>>(list));
      verify(() => mockRepo.getAllTests()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllTests())
          .thenAnswer((_) async => const Left<Failure, List<TestEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<TestEntity>>(failure));
      verify(() => mockRepo.getAllTests()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}