import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_driving_license_application_info_use_case.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/schedule_test/domain/use_case/get_schedule_test_info_use_case.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDrivingLicenseApplicationInfoUseCase extends Mock
    implements GetDrivingLicenseApplicationInfoUseCase {}

class MockTestRepository extends Mock implements TestRepository {}

class MockTestAppointmentsRepository extends Mock
    implements TestAppointmentsRepository {}

class MockTestTypesRepository extends Mock implements TestTypesRepository {}

class MockApplicationTypesRepository extends Mock
    implements ApplicationTypesRepository {}

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(ScheduleTestType.vision);
    registerFallbackValue(ScheduleMode.addNew);
  });

  late MockGetDrivingLicenseApplicationInfoUseCase mockGetDrivingLicenseAppInfo;
  late MockTestRepository mockTestRepo;
  late MockTestAppointmentsRepository mockTestAppointmentsRepo;
  late MockTestTypesRepository mockTestTypesRepo;
  late MockApplicationTypesRepository mockApplicationTypesRepo;
  late MockGetDataSharedPrefUseCase mockGetDataSharedPref;
  late GetScheduleTestInfoUseCase useCase;

  late LocalDrivingLicenseApplicationDetailsReadEntity dummyLocalAppDetails;

  setUp(() {
    mockGetDrivingLicenseAppInfo =
        MockGetDrivingLicenseApplicationInfoUseCase();
    mockTestRepo = MockTestRepository();
    mockTestAppointmentsRepo = MockTestAppointmentsRepository();
    mockTestTypesRepo = MockTestTypesRepository();
    mockApplicationTypesRepo = MockApplicationTypesRepository();
    mockGetDataSharedPref = MockGetDataSharedPrefUseCase();
    useCase = GetScheduleTestInfoUseCase(
      mockGetDrivingLicenseAppInfo,
      mockTestRepo,
      mockTestAppointmentsRepo,
      mockTestTypesRepo,
      mockApplicationTypesRepo,
      mockGetDataSharedPref,
    );

    dummyLocalAppDetails =
        MockLocalDrivingLicenseApplicationDetailsReadEntity();
  });

  group('GetScheduleTestInfoUseCase', () {
    group('call', () {
      test('failure - local app info not found', () async {
        when(() => mockGetDrivingLicenseAppInfo.call(1)).thenAnswer(
          (_) async =>
              const Left<
                Failure,
                LocalDrivingLicenseApplicationDetailsReadEntity
              >(LocalDatabaseFailure()),
        );

        final result = await useCase(
          const LoadScheduleTestInfoParams(
            localDriLiceApplicationId: 1,
            testType: ScheduleTestType.vision,
          ),
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });
  });
}

class MockLocalDrivingLicenseApplicationDetailsReadEntity extends Mock
    implements LocalDrivingLicenseApplicationDetailsReadEntity {}
