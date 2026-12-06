import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_item_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_all_local_driving_license_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late GetAllLocalDrivingLicenseApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockRepo();
    useCase = GetAllLocalDrivingLicenseApplicationUseCase(mockRepo);
  });

  group('GetAllLocalDrivingLicenseApplicationUseCase', () {
    test('success', () async {
      const list = <LocalDrivingLicenseApplicationListItemEntity>[];
      when(() => mockRepo.getAllLocalDrivingLicenseApplications())
          .thenAnswer((_) async => const Right<Failure, List<LocalDrivingLicenseApplicationListItemEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<LocalDrivingLicenseApplicationListItemEntity>>(list));
      verify(() => mockRepo.getAllLocalDrivingLicenseApplications()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllLocalDrivingLicenseApplications())
          .thenAnswer((_) async => const Left<Failure, List<LocalDrivingLicenseApplicationListItemEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<LocalDrivingLicenseApplicationListItemEntity>>(failure));
      verify(() => mockRepo.getAllLocalDrivingLicenseApplications()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
