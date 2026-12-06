import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationTypesRepository extends Mock implements ApplicationTypesRepository {}

void main() {
  late MockApplicationTypesRepository mockRepo;
  late GetApplicationTypesInfoByIDUseCase useCase;
  late ApplicationTypeEntity entity;

  setUp(() {
    mockRepo = MockApplicationTypesRepository();
    useCase = GetApplicationTypesInfoByIDUseCase(mockRepo);
    entity = const ApplicationTypeEntity(applicationTypeId: 1, applicationTypeTitle: 't', applicationTypeFees: 10);
  });

  group('GetApplicationTypesInfoByIDUseCase', () {
    test('success', () async {
      when(() => mockRepo.getApplicationTypeInfoByID(applicationType: 1))
          .thenAnswer((_) async => Right<Failure, ApplicationTypeEntity>(entity));
      final result = await useCase(1);
      expect(result, Right<Failure, ApplicationTypeEntity>(entity));
      verify(() => mockRepo.getApplicationTypeInfoByID(applicationType: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getApplicationTypeInfoByID(applicationType: 1))
          .thenAnswer((_) async => const Left<Failure, ApplicationTypeEntity>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, ApplicationTypeEntity>(failure));
      verify(() => mockRepo.getApplicationTypeInfoByID(applicationType: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
