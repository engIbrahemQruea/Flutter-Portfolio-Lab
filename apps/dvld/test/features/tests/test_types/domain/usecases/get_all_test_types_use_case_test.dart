import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/get_all_test_types_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestTypesRepo extends Mock implements TestTypesRepository {}

void main() {
  late MockTestTypesRepo mockRepo;
  late GetAllTestTypesUseCase useCase;

  setUp(() {
    mockRepo = MockTestTypesRepo();
    useCase = GetAllTestTypesUseCase(mockRepo);
  });

  group('GetAllTestTypesUseCase', () {
    test('success', () async {
      const list = <TestTypeEntity>[];
      when(() => mockRepo.getAllTestTypes())
          .thenAnswer((_) async => const Right<Failure, List<TestTypeEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<TestTypeEntity>>(list));
      verify(() => mockRepo.getAllTestTypes()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllTestTypes())
          .thenAnswer((_) async => const Left<Failure, List<TestTypeEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<TestTypeEntity>>(failure));
      verify(() => mockRepo.getAllTestTypes()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}