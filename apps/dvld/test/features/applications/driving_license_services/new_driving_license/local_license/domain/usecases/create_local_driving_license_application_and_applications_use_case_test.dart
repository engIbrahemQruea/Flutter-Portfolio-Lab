import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/params/create_local_driving_license_application_params.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/create_local_driving_license_application_and_applications_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late CreateLocalDrivingLicenseApplicationAndApplicationsUseCase useCase;

  setUp(() {
    mockRepo = MockRepo();
    useCase = CreateLocalDrivingLicenseApplicationAndApplicationsUseCase(mockRepo);
  });

  group('CreateLocalDrivingLicenseApplicationAndApplicationsUseCase', () {
    test('success', () async {
      final app = ApplicationEntity(applicationId: 1, applicantPersonId: 1, applicationTypeId: 1, applicationDate: DateTime(2024,1,1), applicationStatus: ApplicationStatus.newApp, lastStatusDate: DateTime(2024,1,1), paidFees: 10, createdByUserId: 1);
      final params = CreateLocalDrivingLicenseApplicationParams(applicationEntity: app, licenseClassId: 1);
      when(() => mockRepo.createLocalDrivingLicenseApplicationAndApplications(params))
          .thenAnswer((_) async => const Right<Failure, int>(1));
      final result = await useCase(params);
      expect(result, const Right<Failure, int>(1));
      verify(() => mockRepo.createLocalDrivingLicenseApplicationAndApplications(params)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      final app = ApplicationEntity(applicationId: 1, applicantPersonId: 1, applicationTypeId: 1, applicationDate: DateTime(2024,1,1), applicationStatus: ApplicationStatus.newApp, lastStatusDate: DateTime(2024,1,1), paidFees: 10, createdByUserId: 1);
      final params = CreateLocalDrivingLicenseApplicationParams(applicationEntity: app, licenseClassId: 1);
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.createLocalDrivingLicenseApplicationAndApplications(params))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(params);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.createLocalDrivingLicenseApplicationAndApplications(params)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
