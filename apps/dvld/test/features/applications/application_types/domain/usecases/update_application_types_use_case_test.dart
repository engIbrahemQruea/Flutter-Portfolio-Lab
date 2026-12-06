import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/update_application_types_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationTypesRepository extends Mock implements ApplicationTypesRepository {}

void main() {
  late MockApplicationTypesRepository mockRepo;
  late UpdateApplicationTypesUseCase useCase;
  late ApplicationTypeEntity entity;

  setUp(() {
    mockRepo = MockApplicationTypesRepository();
    useCase = UpdateApplicationTypesUseCase(mockRepo);
    entity = const ApplicationTypeEntity(applicationTypeId: 1, applicationTypeTitle: 't', applicationTypeFees: 10);
  });

  group('UpdateApplicationTypesUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateApplicationType(applicationEntity: entity))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(entity);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateApplicationType(applicationEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateApplicationType(applicationEntity: entity))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(entity);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateApplicationType(applicationEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
