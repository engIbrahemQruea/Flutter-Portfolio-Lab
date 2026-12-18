import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/update_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late UpdateApplicationUseCase useCase;
  late ApplicationEntity app;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = UpdateApplicationUseCase(mockRepo);
    app = ApplicationEntity(applicationId: 1, applicantPersonId: 1, applicationTypeId: 1, applicationDate: DateTime(2024,1,1), applicationStatus: ApplicationStatus.newApp, lastStatusDate: DateTime(2024,1,1), paidFees: 10, createdByUserId: 1);
  });

  group('UpdateApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateApplication(applicationEntity: app))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(app);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateApplication(applicationEntity: app)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateApplication(applicationEntity: app))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(app);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateApplication(applicationEntity: app)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}

