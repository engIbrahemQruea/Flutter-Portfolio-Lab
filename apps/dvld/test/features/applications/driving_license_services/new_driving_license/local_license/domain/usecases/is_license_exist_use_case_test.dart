import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_application_info_by_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/is_license_exist_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLocalRepo extends Mock
    implements LocalDrivingLicenseApplicationRepository {}

class MockLicenseRepo extends Mock implements LicenseRepository {}

class MockGetAppInfo extends Mock implements GetApplicationInfoByIDUseCase {}

void main() {
  late MockLocalRepo localRepo;
  late MockLicenseRepo licenseRepo;
  late MockGetAppInfo getAppInfo;
  late IsLicenseExistUseCase useCase;

  setUp(() {
    localRepo = MockLocalRepo();
    licenseRepo = MockLicenseRepo();
    getAppInfo = MockGetAppInfo();
    useCase = IsLicenseExistUseCase(localRepo, licenseRepo, getAppInfo);
  });

  group('IsLicenseExistUseCase', () {
    test('failure on local repo', () async {
      const failure = LocalDatabaseFailure();
      when(
        () => localRepo.getLocalDrivingLicenseApplicationInfoByID(
          localDriLiceApplicationId: 1,
        ),
      ).thenAnswer(
        (_) async =>
            const Left<Failure, LocalDrivingLicenseApplicationEntity>(failure),
      );
      final result = await useCase(localDrLApp: 1);
      expect(result, const Left<Failure, bool>(failure));
    });
  });
}
