import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_all_application_types_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationTypesRepository extends Mock implements ApplicationTypesRepository {}

void main() {
  late MockApplicationTypesRepository mockRepo;
  late GetAllApplicationTypesUseCase useCase;

  setUp(() {
    mockRepo = MockApplicationTypesRepository();
    useCase = GetAllApplicationTypesUseCase(mockRepo);
  });

  group('GetAllApplicationTypesUseCase', () {
    test('success', () async {
      const list = <ApplicationTypeEntity>[];
      when(() => mockRepo.getAllApplicationTypes())
          .thenAnswer((_) async => const Right<Failure, List<ApplicationTypeEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<ApplicationTypeEntity>>(list));
      verify(() => mockRepo.getAllApplicationTypes()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllApplicationTypes())
          .thenAnswer((_) async => const Left<Failure, List<ApplicationTypeEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<ApplicationTypeEntity>>(failure));
      verify(() => mockRepo.getAllApplicationTypes()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
