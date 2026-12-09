import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_constraints.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_info_entity.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/schedule_test/domain/use_case/get_schedule_test_info_use_case.dart';
import 'package:dvld/features/tests/schedule_test/domain/use_case/save_schedule_test_info_use_case.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/tests/schedule_test/ui/logic/schedule_test/schedule_test_cubit.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetScheduleTestInfoUseCase extends Mock
    implements GetScheduleTestInfoUseCase {}

class MockSaveScheduleTestAppointmentUseCase extends Mock
    implements SaveScheduleTestAppointmentUseCase {}

class MockLocalDrivingLicenseApplicationDetailsReadEntity extends Fake
    implements LocalDrivingLicenseApplicationDetailsReadEntity {
  @override
  LocalDrivingLicenseApplicationEntity get localApplicationEntity =>
      LocalDrivingLicenseApplicationEntity(
        applicationId: 1,
        licenseClassId: 1,
        localDrLiAppId: 1,
      );

  @override
  ApplicationEntity get applicationEntity => ApplicationEntity(
    applicationId: 1,
    applicantPersonId: 1,
    applicationTypeId: 1,
    applicationDate: DateTime(2024, 1, 1),
    applicationStatus: ApplicationStatus.newApp,
    lastStatusDate: DateTime(2024, 1, 1),
    paidFees: 100,
    createdByUserId: 1,
  );

  @override
  LicenseClassEntity get licenseClassEntity => LicenseClassEntity(
    licenseClassId: 1,
    className: 'Class A',
    classDescription: 'Description',
    minimumAllowedAge: 18,
    defaultValidityLength: 10,
    classFees: 100,
  );

  @override
  PeopleEntity get personEntity => PeopleEntity(
    personId: 1,
    nationalNo: '123456789',
    firstName: 'John',
    secondName: 'Doe',
    lastName: 'Smith',
    dateOfBirth: '2000-01-01',
    gender: 1,
    address: 'Address',
    phone: '123456789',
    nationalityCountryId: 1,
  );

  @override
  ApplicationTypeEntity get applicationTypeEntity => ApplicationTypeEntity(
    applicationTypeId: 1,
    applicationTypeTitle: 'New License',
    applicationTypeFees: 100,
  );

  @override
  UserEntity get userEntity => UserEntity(
    userID: 1,
    personID: 1,
    userName: 'user',
    password: 'pass',
    isActive: true,
  );

  @override
  LoginEntity get loginEntity => LoginEntity(
    userId: 1,
    personId: 1,
    userName: 'user',
    password: 'pass',
    isActive: true,
  );

  @override
  int get passedTestsCount => 0;
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      LoadScheduleTestInfoParams(
        localDriLiceApplicationId: 1,
        testType: ScheduleTestType.vision,
      ),
    );
    registerFallbackValue(ScheduleTestType.vision);
    registerFallbackValue(ScheduleMode.addNew);
    registerFallbackValue(ScheduleTestCreationMode.firstTime);
    registerFallbackValue(
      ScheduleTestInfoEntity(
        testType: TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision',
          testTypeDescription: 'Vision test',
          testTypeFees: 50.0,
        ),
        localApplicationDetailsReadEntity:
            MockLocalDrivingLicenseApplicationDetailsReadEntity(),
        trialNumber: 0,
        testFees: 50.0,
        retakeFees: 0.0,
        constraint: const NoConstraintViolated(),
        mode: ScheduleMode.addNew,
        scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
      ),
    );
    registerFallbackValue((
      currentUserId: 1,
      localDLApplicationID: 1,
      paidFees: 50.0,
      personID: 1,
      selectedDate: DateTime(2024, 1, 1),
      testFees: 50.0,
      testTypeID: 1,
    ));
  });

  late MockGetScheduleTestInfoUseCase mockLoadInfoUseCase;
  late MockSaveScheduleTestAppointmentUseCase mockSaveAppointmentUseCase;
  late ScheduleTestCubit cubit;

  late ScheduleTestInfoEntity dummyScheduleInfo;

  setUp(() {
    mockLoadInfoUseCase = MockGetScheduleTestInfoUseCase();
    mockSaveAppointmentUseCase = MockSaveScheduleTestAppointmentUseCase();
    cubit = ScheduleTestCubit(mockLoadInfoUseCase, mockSaveAppointmentUseCase);

    dummyScheduleInfo = ScheduleTestInfoEntity(
      testType: TestTypeEntity(
        testTypeId: 1,
        testTypeTitle: 'Vision',
        testTypeDescription: 'Vision test',
        testTypeFees: 50.0,
      ),
      localApplicationDetailsReadEntity:
          MockLocalDrivingLicenseApplicationDetailsReadEntity(),
      trialNumber: 0,
      testFees: 50.0,
      retakeFees: 0.0,
      constraint: const NoConstraintViolated(),
      mode: ScheduleMode.addNew,
      scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('ScheduleTestCubit', () {
    group('Initial State', () {
      test('initial state is ScheduleTestInitial', () {
        expect(cubit.state, isA<ScheduleTestInitial>());
      });
    });

    group('loadData', () {
      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'emits [Loading, Loaded] when loadInfoUseCase succeeds (first time)',
        build: () {
          when(() => mockLoadInfoUseCase.call(any())).thenAnswer(
            (_) async => Right<Failure, ScheduleTestInfoEntity>(
              ScheduleTestInfoEntity(
                testType: TestTypeEntity(
                  testTypeId: 1,
                  testTypeTitle: 'Vision',
                  testTypeDescription: 'Vision test',
                  testTypeFees: 50.0,
                ),
                localApplicationDetailsReadEntity:
                    MockLocalDrivingLicenseApplicationDetailsReadEntity(),
                trialNumber: 0,
                testFees: 50.0,
                retakeFees: 0.0,
                constraint: const NoConstraintViolated(),
                mode: ScheduleMode.addNew,
                scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
              ),
            ),
          );
          return cubit;
        },
        act: (cubit) =>
            cubit.loadData(localAppId: 1, testType: ScheduleTestType.vision),
        expect: () => [isA<ScheduleTestLoading>(), isA<ScheduleTestLoaded>()],
      );

      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'emits [Loading, Loaded] with update mode when appointmentId provided',
        build: () {
          final infoWithAppointment = ScheduleTestInfoEntity(
            testType: TestTypeEntity(
              testTypeId: 1,
              testTypeTitle: 'Vision',
              testTypeDescription: 'Vision test',
              testTypeFees: 50.0,
            ),
            localApplicationDetailsReadEntity:
                MockLocalDrivingLicenseApplicationDetailsReadEntity(),
            trialNumber: 0,
            testFees: 50.0,
            retakeFees: 0.0,
            constraint: const NoConstraintViolated(),
            mode: ScheduleMode.update,
            scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
            testAppointment: TestAppointmentEntity(
              testAppointmentID: TestAppointmentId(1),
              appointmentDate: DateTime(2024, 1, 1),
              paidFees: 100.0,
              isLocked: false,
              testTypeID: TestTypeId(1),
              localDrLiApplicationID: LocalLicenseAppId(1),
              createdByUserID: UserId(1),
            ),
          );
          when(() => mockLoadInfoUseCase.call(any())).thenAnswer(
            (_) async =>
                Right<Failure, ScheduleTestInfoEntity>(infoWithAppointment),
          );
          return cubit;
        },
        act: (cubit) => cubit.loadData(
          localAppId: 1,
          testType: ScheduleTestType.vision,
          appointmentId: 1,
        ),
        expect: () => [
          isA<ScheduleTestLoading>(),
          isA<ScheduleTestLoaded>().having(
            (s) => s.info.mode,
            'mode',
            ScheduleMode.update,
          ),
        ],
      );

      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'emits [Loading, Failure] when loadInfoUseCase fails',
        build: () {
          when(() => mockLoadInfoUseCase.call(any())).thenAnswer(
            (_) async => const Left<Failure, ScheduleTestInfoEntity>(
              LocalDatabaseFailure('Database error'),
            ),
          );
          return cubit;
        },
        act: (cubit) =>
            cubit.loadData(localAppId: 1, testType: ScheduleTestType.vision),
        expect: () => [
          isA<ScheduleTestLoading>(),
          isA<ScheduleTestFailure>().having(
            (s) => s.errorMessage,
            'message',
            'Database error',
          ),
        ],
      );
    });

    group('updateSelectedDate', () {
      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'updates selectedDate when in Loaded state',
        build: () {
          when(() => mockLoadInfoUseCase.call(any())).thenAnswer(
            (_) async => Right<Failure, ScheduleTestInfoEntity>(
              ScheduleTestInfoEntity(
                testType: TestTypeEntity(
                  testTypeId: 1,
                  testTypeTitle: 'Vision',
                  testTypeDescription: 'Vision test',
                  testTypeFees: 50.0,
                ),
                localApplicationDetailsReadEntity:
                    MockLocalDrivingLicenseApplicationDetailsReadEntity(),
                trialNumber: 0,
                testFees: 50.0,
                retakeFees: 0.0,
                constraint: const NoConstraintViolated(),
                mode: ScheduleMode.addNew,
                scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
              ),
            ),
          );
          return cubit;
        },
        seed: () => ScheduleTestLoaded(
          info: ScheduleTestInfoEntity(
            testType: TestTypeEntity(
              testTypeId: 1,
              testTypeTitle: 'Vision',
              testTypeDescription: 'Vision test',
              testTypeFees: 50.0,
            ),
            localApplicationDetailsReadEntity:
                MockLocalDrivingLicenseApplicationDetailsReadEntity(),
            trialNumber: 0,
            testFees: 50.0,
            retakeFees: 0.0,
            constraint: const NoConstraintViolated(),
            mode: ScheduleMode.addNew,
            scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
          ),
          selectedDate: DateTime(2024, 1, 1),
        ),
        act: (cubit) => cubit.updateSelectedDate(DateTime(2024, 1, 15)),
        expect: () => [
          isA<ScheduleTestLoaded>().having(
            (s) => s.selectedDate,
            'date',
            DateTime(2024, 1, 15),
          ),
        ],
      );

      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'does nothing when not in Loaded state',
        build: () => cubit,
        act: (cubit) => cubit.updateSelectedDate(DateTime(2024, 1, 15)),
        expect: () => [],
      );
    });

    group('saveAppointment', () {
      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'emits [Submitting, Success] when save succeeds',
        build: () {
          when(
            () => mockSaveAppointmentUseCase.call(any(), any(), any()),
          ).thenAnswer((_) async => const Right<Failure, int>(1));
          return cubit;
        },
        seed: () => ScheduleTestLoaded(
          info: ScheduleTestInfoEntity(
            testType: TestTypeEntity(
              testTypeId: 1,
              testTypeTitle: 'Vision',
              testTypeDescription: 'Vision test',
              testTypeFees: 50.0,
            ),
            localApplicationDetailsReadEntity:
                MockLocalDrivingLicenseApplicationDetailsReadEntity(),
            trialNumber: 0,
            testFees: 50.0,
            retakeFees: 0.0,
            constraint: const NoConstraintViolated(),
            mode: ScheduleMode.addNew,
            scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
          ),
          selectedDate: DateTime(2024, 1, 15),
        ),
        act: (cubit) => cubit.saveAppointment(),
        expect: () => [
          isA<ScheduleTestSubmitting>(),
          isA<ScheduleTestSuccess>().having(
            (s) => s.message,
            'message',
            'Data Saved Successfully.',
          ),
        ],
      );

      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'emits [Submitting, Failure] when save fails',
        build: () {
          when(
            () => mockSaveAppointmentUseCase.call(any(), any(), any()),
          ).thenAnswer(
            (_) async =>
                const Left<Failure, int>(BusinessRuleFailure('Save failed')),
          );
          return cubit;
        },
        seed: () => ScheduleTestLoaded(
          info: ScheduleTestInfoEntity(
            testType: TestTypeEntity(
              testTypeId: 1,
              testTypeTitle: 'Vision',
              testTypeDescription: 'Vision test',
              testTypeFees: 50.0,
            ),
            localApplicationDetailsReadEntity:
                MockLocalDrivingLicenseApplicationDetailsReadEntity(),
            trialNumber: 0,
            testFees: 50.0,
            retakeFees: 0.0,
            constraint: const NoConstraintViolated(),
            mode: ScheduleMode.addNew,
            scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
          ),
          selectedDate: DateTime(2024, 1, 15),
        ),
        act: (cubit) => cubit.saveAppointment(),
        expect: () => [
          isA<ScheduleTestSubmitting>(),
          isA<ScheduleTestFailure>().having(
            (s) => s.errorMessage,
            'message',
            'Save failed',
          ),
        ],
      );

      blocTest<ScheduleTestCubit, ScheduleTestCubitState>(
        'does nothing when not in Loaded state',
        build: () => cubit,
        act: (cubit) => cubit.saveAppointment(),
        expect: () => [],
      );
    });
  });
}
