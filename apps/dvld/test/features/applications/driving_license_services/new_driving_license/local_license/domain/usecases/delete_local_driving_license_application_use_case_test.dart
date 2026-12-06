import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/delete_local_driving_license_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late DeleteLocalDrivingLicenseApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockRepo();
    useCase = DeleteLocalDrivingLicenseApplicationUseCase(mockRepo);
  });

  group('DeleteLocalDrivingLicenseApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.deleteLocalDrivingLicenseApplication(localDriLiceApplicationId: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.deleteLocalDrivingLicenseApplication(localDriLiceApplicationId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.deleteLocalDrivingLicenseApplication(localDriLiceApplicationId: 1))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.deleteLocalDrivingLicenseApplication(localDriLiceApplicationId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
