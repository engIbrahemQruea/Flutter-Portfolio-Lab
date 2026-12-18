import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/update_local_driving_license_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late UpdateLocalDrivingLicenseApplicationUseCase useCase;
  late LocalDrivingLicenseApplicationEntity entity;

  setUp(() {
    mockRepo = MockRepo();
    useCase = UpdateLocalDrivingLicenseApplicationUseCase(mockRepo);
    entity = const LocalDrivingLicenseApplicationEntity(applicationId: 1, licenseClassId: 1);
  });

  group('UpdateLocalDrivingLicenseApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateLocalDrivingLicenseApplication(localDrivingLicenseApplicationEntity: entity))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(entity);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateLocalDrivingLicenseApplication(localDrivingLicenseApplicationEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateLocalDrivingLicenseApplication(localDrivingLicenseApplicationEntity: entity))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(entity);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateLocalDrivingLicenseApplication(localDrivingLicenseApplicationEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
