import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/add_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late AddApplicationUseCase useCase;
  late ApplicationEntity app;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = AddApplicationUseCase(mockRepo);
    app = ApplicationEntity(applicationId: 1, applicantPersonId: 1, applicationTypeId: 1, applicationDate: DateTime(2024,1,1), applicationStatus: ApplicationStatus.newApp, lastStatusDate: DateTime(2024,1,1), paidFees: 10, createdByUserId: 1);
  });

  group('AddApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.addNewApplication(applicationEntity: app))
          .thenAnswer((_) async => const Right<Failure, int>(1));
      final result = await useCase(app);
      expect(result, const Right<Failure, int>(1));
      verify(() => mockRepo.addNewApplication(applicationEntity: app)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.addNewApplication(applicationEntity: app))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(app);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.addNewApplication(applicationEntity: app)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}

