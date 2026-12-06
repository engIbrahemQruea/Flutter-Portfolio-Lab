import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_application_info_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late GetApplicationInfoByIDUseCase useCase;
  late ApplicationEntity app;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = GetApplicationInfoByIDUseCase(mockRepo);
    app = ApplicationEntity(applicationId: 1, applicantPersonId: 1, applicationTypeId: 1, applicationDate: DateTime(2024,1,1), applicationStatus: ApplicationStatus.newApp, lastStatusDate: DateTime(2024,1,1), paidFees: 10, createdByUserId: 1);
  });

  group('GetApplicationInfoByIDUseCase', () {
    test('success', () async {
      when(() => mockRepo.getApplicationInfoByID(applicationId: 1))
          .thenAnswer((_) async => Right<Failure, ApplicationEntity>(app));
      final result = await useCase(1);
      expect(result, Right<Failure, ApplicationEntity>(app));
      verify(() => mockRepo.getApplicationInfoByID(applicationId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getApplicationInfoByID(applicationId: 1))
          .thenAnswer((_) async => const Left<Failure, ApplicationEntity>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, ApplicationEntity>(failure));
      verify(() => mockRepo.getApplicationInfoByID(applicationId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}

