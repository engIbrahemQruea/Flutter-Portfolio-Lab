import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_license_class_by_license_class_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late GetLicenseClassByLicenseClassIdUseCase useCase;
  late LicenseClassEntity entity;

  setUp(() {
    mockRepo = MockRepo();
    useCase = GetLicenseClassByLicenseClassIdUseCase(mockRepo);
    entity = const LicenseClassEntity(licenseClassId: 1, className: 'c', classDescription: 'd', minimumAllowedAge: 18, defaultValidityLength: 10, classFees: 100);
  });

  group('GetLicenseClassByLicenseClassIdUseCase', () {
    test('success', () async {
      when(() => mockRepo.getLicenseClassByLicenseClassID(licenseClassId: 1))
          .thenAnswer((_) async => Right<Failure, LicenseClassEntity>(entity));
      final result = await useCase(1);
      expect(result, Right<Failure, LicenseClassEntity>(entity));
      verify(() => mockRepo.getLicenseClassByLicenseClassID(licenseClassId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getLicenseClassByLicenseClassID(licenseClassId: 1))
          .thenAnswer((_) async => const Left<Failure, LicenseClassEntity>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, LicenseClassEntity>(failure));
      verify(() => mockRepo.getLicenseClassByLicenseClassID(licenseClassId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
