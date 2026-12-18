import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/delete_local_dr_li_app_and_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}

void main() {
  late MockRepo mockRepo;
  late DeleteLocalDrLiAppAndApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockRepo();
    useCase = DeleteLocalDrLiAppAndApplicationUseCase(mockRepo);
  });

  group('DeleteLocalDrLiAppAndApplicationUseCase', () {
    test('failure on first repo call', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getLocalDrivingLicenseApplicationInfoByID(localDriLiceApplicationId: 1))
          .thenAnswer((_) async => const Left<Failure, LocalDrivingLicenseApplicationEntity>(failure));
      final result = await useCase(localDriLiceApplicationId: 1);
      expect(result, const Left<Failure, bool>(failure));
    });
  });
}
