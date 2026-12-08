import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_all_license_classes_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock
    implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late GetAllLicenseClassesUseCase useCase;

  setUp(() {
    mockRepo = MockRepo();
    useCase = GetAllLicenseClassesUseCase(mockRepo);
  });

  group('GetAllLicenseClassesUseCase', () {
    test('success', () async {
      const list = <LicenseClassEntity>[];
      when(() => mockRepo.getAllLicenseClasses()).thenAnswer(
        (_) async => const Right<Failure, List<LicenseClassEntity>>(list),
      );
      final result = await useCase();
      expect(result, const Right<Failure, List<LicenseClassEntity>>(list));
      verify(() => mockRepo.getAllLicenseClasses()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllLicenseClasses()).thenAnswer(
        (_) async => const Left<Failure, List<LicenseClassEntity>>(failure),
      );
      final result = await useCase();
      expect(result, const Left<Failure, List<LicenseClassEntity>>(failure));
      verify(() => mockRepo.getAllLicenseClasses()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
