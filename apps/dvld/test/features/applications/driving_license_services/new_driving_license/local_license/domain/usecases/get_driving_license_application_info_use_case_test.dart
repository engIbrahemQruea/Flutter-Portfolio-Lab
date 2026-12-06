import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_driving_license_application_info_use_case.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_passed_test_count_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLocalRepo extends Mock implements LocalDrivingLicenseApplicationRepository {}
class MockAppsRepo extends Mock implements ApplicationsRepository {}
class MockPeopleRepos extends Mock implements PeopleRepos {}
class MockAppTypesRepo extends Mock implements ApplicationTypesRepository {}
class MockUserRepo extends Mock implements UserRepository {}
class MockPassedTestCount extends Mock implements GetPassedTestCountUseCase {}

void main() {
  late MockLocalRepo localRepo;
  late MockAppsRepo appsRepo;
  late MockPeopleRepos peopleRepo;
  late MockAppTypesRepo appTypesRepo;
  late MockUserRepo userRepo;
  late MockPassedTestCount passedTestCount;
  late GetDrivingLicenseApplicationInfoUseCase useCase;

  setUp(() {
    localRepo = MockLocalRepo();
    appsRepo = MockAppsRepo();
    peopleRepo = MockPeopleRepos();
    appTypesRepo = MockAppTypesRepo();
    userRepo = MockUserRepo();
    passedTestCount = MockPassedTestCount();
    useCase = GetDrivingLicenseApplicationInfoUseCase(localRepo, appsRepo, peopleRepo, appTypesRepo, userRepo, passedTestCount);
  });

  group('GetDrivingLicenseApplicationInfoUseCase', () {
    test('failure on local repo', () async {
      const failure = LocalDatabaseFailure();
      when(() => localRepo.getLocalDrivingLicenseApplicationInfoByID(localDriLiceApplicationId: 1))
          .thenAnswer((_) async => const Left<Failure, LocalDrivingLicenseApplicationEntity>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, LocalDrivingLicenseApplicationDetailsReadEntity>(failure));
    });
  });
}
