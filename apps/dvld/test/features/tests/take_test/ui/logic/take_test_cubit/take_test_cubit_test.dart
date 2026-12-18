import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/take_test/domain/entities/take_test_info_read_entity.dart';
import 'package:dvld/features/tests/take_test/domain/use_case/get_take_test_info_use_case.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/add_new_test_use_case.dart';
import 'package:dvld/features/tests/take_test/ui/logic/take_test_cubit/take_test_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetTakeTestInfoUseCase extends Mock implements GetTakeTestInfoUseCase {}
class MockAddNewTestUseCase extends Mock implements AddNewTestUseCase {}
class MockGetDataSharedPrefUseCase extends Mock implements GetDataSharedPrefUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(TestEntity(
      testAppointmentId: 1,
      testResult: TestResult.pass,
      createdByUserId: 1,
    ));
    registerFallbackValue(TestEntity(
      testAppointmentId: 1,
      testResult: TestResult.fail,
      createdByUserId: 1,
    ));
  });

  late MockGetTakeTestInfoUseCase mockGetTakeTestInfo;
  late MockAddNewTestUseCase mockAddNewTest;
  late MockGetDataSharedPrefUseCase mockGetDataSharedPref;
  late TakeTestCubit cubit;

  setUp(() {
    mockGetTakeTestInfo = MockGetTakeTestInfoUseCase();
    mockAddNewTest = MockAddNewTestUseCase();
    mockGetDataSharedPref = MockGetDataSharedPrefUseCase();
    cubit = TakeTestCubit(mockGetTakeTestInfo, mockAddNewTest, mockGetDataSharedPref);
  });

  tearDown(() {
    cubit.close();
  });

  group('TakeTestCubit', () {
    group('Initial State', () {
      test('initial state has correct default values', () {
        expect(cubit.state.takeTestStatus, equals(TakeTestStatus.initial));
        expect(cubit.state.takeTestInfoEntity, isNull);
        expect(cubit.state.selectedResultTest, isFalse);
        expect(cubit.state.isLucked, isFalse);
        expect(cubit.state.notes, isNull);
        expect(cubit.state.errorMessage, isNull);
      });
    });

    group('loadTakeTestData', () {
      late TakeTestInfoReadEntity takeTestInfo;

      setUp(() {
        takeTestInfo = TakeTestInfoReadEntity(
          testAppointmentEntity: TestAppointmentEntity(
            testAppointmentID: TestAppointmentId(1),
            appointmentDate: DateTime(2024, 1, 1),
            paidFees: 100.0,
            isLocked: false,
            testTypeID: TestTypeId(1),
            localDrLiApplicationID: LocalLicenseAppId(1),
            createdByUserID: UserId(1),
          ),
          localAppDetailsReadEntity: LocalDrivingLicenseApplicationDetailsReadEntity(
            localApplicationEntity: LocalDrivingLicenseApplicationEntity(
              applicationId: 1,
              licenseClassId: 1,
            ),
            applicationEntity: ApplicationEntity(
              applicationId: 1,
              applicantPersonId: 1,
              applicationTypeId: 1,
              applicationDate: DateTime(2024, 1, 1),
              applicationStatus: ApplicationStatus.newApp,
              lastStatusDate: DateTime(2024, 1, 1),
              paidFees: 100,
              createdByUserId: 1,
            ),
            licenseClassEntity: LicenseClassEntity(
              licenseClassId: 1,
              className: 'Class A',
              classDescription: 'Description',
              minimumAllowedAge: 18,
              defaultValidityLength: 10,
              classFees: 100,
            ),
            personEntity: PeopleEntity(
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
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'New License',
              applicationTypeFees: 100,
            ),
            userEntity: UserEntity(
              personID: 1,
              userName: 'user',
              password: 'pass',
              isActive: true,
            ),
            passedTestsCount: 0,
          ),
          trialNumber: 1,
        );
      });

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'emits [loading, loaded] when use case succeeds',
        build: () {
          when(() => mockGetTakeTestInfo.call(1))
              .thenAnswer((_) async => Right<Failure, TakeTestInfoReadEntity>(takeTestInfo));
          return cubit;
        },
        act: (cubit) => cubit.loadTakeTestData(testAppointmentID: 1),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loading),
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loaded)
              .having((s) => s.takeTestInfoEntity, 'entity', takeTestInfo)
              .having((s) => s.isLucked, 'isLucked', false),
        ],
      );

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'emits [loading, failure] when use case fails',
        build: () {
          when(() => mockGetTakeTestInfo.call(1))
              .thenAnswer((_) async => const Left<Failure, TakeTestInfoReadEntity>(LocalDatabaseFailure()));
          return cubit;
        },
        act: (cubit) => cubit.loadTakeTestData(testAppointmentID: 1),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loading),
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.failure),
        ],
      );
    });

    group('saveTakeTest', () {
      late TakeTestCubitState loadedState;
      late LoginEntity loginEntity;

      setUp(() {
        loadedState = TakeTestCubitState(
          takeTestStatus: TakeTestStatus.loaded,
          takeTestInfoEntity: TakeTestInfoReadEntity(
            testAppointmentEntity: TestAppointmentEntity(
              testAppointmentID: TestAppointmentId(1),
              appointmentDate: DateTime(2024, 1, 1),
              paidFees: 100.0,
              isLocked: false,
              testTypeID: TestTypeId(1),
              localDrLiApplicationID: LocalLicenseAppId(1),
              createdByUserID: UserId(1),
            ),
            localAppDetailsReadEntity: LocalDrivingLicenseApplicationDetailsReadEntity(
              localApplicationEntity: LocalDrivingLicenseApplicationEntity(
                applicationId: 1,
                licenseClassId: 1,
              ),
              applicationEntity: ApplicationEntity(
                applicationId: 1,
                applicantPersonId: 1,
                applicationTypeId: 1,
                applicationDate: DateTime(2024, 1, 1),
                applicationStatus: ApplicationStatus.newApp,
                lastStatusDate: DateTime(2024, 1, 1),
                paidFees: 100,
                createdByUserId: 1,
              ),
              licenseClassEntity: LicenseClassEntity(
                licenseClassId: 1,
                className: 'Class A',
                classDescription: 'Description',
                minimumAllowedAge: 18,
                defaultValidityLength: 10,
                classFees: 100,
              ),
              personEntity: PeopleEntity(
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
              ),
              applicationTypeEntity: ApplicationTypeEntity(
                applicationTypeId: 1,
                applicationTypeTitle: 'New License',
                applicationTypeFees: 100,
              ),
              userEntity: UserEntity(
                personID: 1,
                userName: 'user',
                password: 'pass',
                isActive: true,
              ),
              passedTestsCount: 0,
            ),
            trialNumber: 1,
          ),
          selectedResultTest: true,
          isLucked: false,
          notes: 'Test notes',
        );

        loginEntity = LoginEntity(
          userId: 1,
          personId: 1,
          userName: 'user',
          password: 'pass',
          isActive: true,
        );
      });

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'emits [loading, failure] when user not found',
        build: () {
          when(() => mockGetDataSharedPref(stringKey: sharedPrefKeyCurrentUser))
              .thenAnswer((_) async => null);
          return cubit;
        },
        seed: () => loadedState,
        act: (cubit) => cubit.saveTakeTest(),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loading),
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', 'User not found'),
        ],
      );

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'emits [loading, success] when save succeeds with pass result',
        build: () {
          when(() => mockGetDataSharedPref(stringKey: sharedPrefKeyCurrentUser))
              .thenAnswer((_) async => loginEntity);
          when(() => mockAddNewTest.call(any()))
              .thenAnswer((_) async => const Right<Failure, int>(1));
          return cubit;
        },
        seed: () => loadedState,
        act: (cubit) => cubit.saveTakeTest(),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loading),
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.success)
              .having((s) => s.isLucked, 'isLucked', true),
        ],
      );

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'emits [loading, success] when save succeeds with fail result',
        build: () {
          when(() => mockGetDataSharedPref(stringKey: sharedPrefKeyCurrentUser))
              .thenAnswer((_) async => loginEntity);
          when(() => mockAddNewTest.call(any()))
              .thenAnswer((_) async => const Right<Failure, int>(1));
          return cubit;
        },
        seed: () => loadedState.copyWith(selectedResultTest: false),
        act: (cubit) => cubit.saveTakeTest(),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loading),
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.success)
              .having((s) => s.isLucked, 'isLucked', true),
        ],
      );

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'emits [loading, failure] when add new test fails',
        build: () {
          when(() => mockGetDataSharedPref(stringKey: sharedPrefKeyCurrentUser))
              .thenAnswer((_) async => loginEntity);
          when(() => mockAddNewTest.call(any()))
              .thenAnswer((_) async => const Left<Failure, int>(LocalDatabaseFailure('Save failed')));
          return cubit;
        },
        seed: () => loadedState,
        act: (cubit) => cubit.saveTakeTest(),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.loading),
          isA<TakeTestCubitState>().having((s) => s.takeTestStatus, 'status', TakeTestStatus.failure)
              .having((s) => s.errorMessage, 'errorMessage', 'Save failed'),
        ],
      );
    });

    group('onChangeRadioOption', () {
      blocTest<TakeTestCubit, TakeTestCubitState>(
        'updates selectedResultTest to true',
        build: () => cubit,
        act: (cubit) => cubit.onChangeRadioOption(true),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.selectedResultTest, 'selected', true),
        ],
      );

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'updates selectedResultTest to false',
        build: () => cubit,
        act: (cubit) => cubit.onChangeRadioOption(false),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.selectedResultTest, 'selected', false),
        ],
      );
    });

    group('onChangeNotes', () {
      blocTest<TakeTestCubit, TakeTestCubitState>(
        'updates notes',
        build: () => cubit,
        act: (cubit) => cubit.onChangeNotes('New notes'),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.notes, 'notes', 'New notes'),
        ],
      );

      blocTest<TakeTestCubit, TakeTestCubitState>(
        'updates notes to empty string',
        build: () => cubit,
        act: (cubit) => cubit.onChangeNotes(''),
        expect: () => [
          isA<TakeTestCubitState>().having((s) => s.notes, 'notes', ''),
        ],
      );
    });
  });
}