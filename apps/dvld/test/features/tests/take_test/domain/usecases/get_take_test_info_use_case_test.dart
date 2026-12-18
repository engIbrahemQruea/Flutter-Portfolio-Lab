import 'package:dartz/dartz.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_driving_license_application_info_use_case.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/take_test/domain/use_case/get_take_test_info_use_case.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock
    implements TestAppointmentsRepository {}

class MockTestRepo extends Mock implements TestRepository {}

class MockGetDrivingLicenseAppInfo extends Mock
    implements GetDrivingLicenseApplicationInfoUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(<TestTypeEntity>[]);
    registerFallbackValue(
      TestTypeEntity(
        testTypeId: 1,
        testTypeTitle: 'Test',
        testTypeDescription: 'Desc',
        testTypeFees: 10.0,
      ),
    );
    registerFallbackValue(
      TestAppointmentEntity(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      ),
    );
    registerFallbackValue(
      TestEntity(
        testID: 1,
        testAppointmentId: 1,
        testResult: TestResult.pass,
        createdByUserId: 1,
      ),
    );
  });

  late MockTestAppointmentsRepo mockAppointmentsRepo;
  late MockTestRepo mockTestRepo;
  late MockGetDrivingLicenseAppInfo mockGetAppInfo;
  late GetTakeTestInfoUseCase useCase;

  late LocalDrivingLicenseApplicationDetailsReadEntity dummyLocalAppDetails;

  setUp(() {
    mockAppointmentsRepo = MockTestAppointmentsRepo();
    mockTestRepo = MockTestRepo();
    mockGetAppInfo = MockGetDrivingLicenseAppInfo();
    useCase = GetTakeTestInfoUseCase(
      mockAppointmentsRepo,
      mockGetAppInfo,
      mockTestRepo,
    );

    // Create a dummy local app details for mocking
    final localApplicationEntity = LocalDrivingLicenseApplicationEntity(
      applicationId: 1,
      licenseClassId: 1,
    );
    final applicationEntity = ApplicationEntity(
      applicationId: 1,
      applicantPersonId: 1,
      applicationTypeId: 1,
      applicationDate: DateTime(2024, 1, 1),
      applicationStatus: ApplicationStatus.newApp,
      lastStatusDate: DateTime(2024, 1, 1),
      paidFees: 100,
      createdByUserId: 1,
    );
    final licenseClassEntity = LicenseClassEntity(
      licenseClassId: 1,
      className: 'Class A',
      classDescription: 'Description',
      minimumAllowedAge: 18,
      defaultValidityLength: 10,
      classFees: 100,
    );
    final personEntity = PeopleEntity(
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
    final applicationTypeEntity = ApplicationTypeEntity(
      applicationTypeId: 1,
      applicationTypeTitle: 'New License',
      applicationTypeFees: 100,
    );
    final userEntity = UserEntity(
      personID: 1,
      userName: 'user',
      password: 'pass',
      isActive: true,
    );

    dummyLocalAppDetails = LocalDrivingLicenseApplicationDetailsReadEntity(
      localApplicationEntity: localApplicationEntity,
      applicationEntity: applicationEntity,
      licenseClassEntity: licenseClassEntity,
      personEntity: personEntity,
      applicationTypeEntity: applicationTypeEntity,
      userEntity: userEntity,
      passedTestsCount: 0,
    );
  });

  group('GetTakeTestInfoUseCase', () {
    group('call', () {
      test(
        'success - appointment not locked, returns entity without testEntity',
        () async {
          final appointment = TestAppointmentEntity(
            testAppointmentID: TestAppointmentId(1),
            appointmentDate: DateTime(2024, 1, 1),
            paidFees: 100.0,
            isLocked: false,
            testTypeID: TestTypeId(1),
            localDrLiApplicationID: LocalLicenseAppId(1),
            createdByUserID: UserId(1),
          );

          when(
            () => mockAppointmentsRepo.getTestAppointmentInfoByID(
              testAppointmentID: 1,
            ),
          ).thenAnswer(
            (_) async => Right<Failure, TestAppointmentEntity>(appointment),
          );
          when(
            () => mockTestRepo.getTotalTrialsPerTest(
              localDLApplicationID: 1,
              testID: 1,
            ),
          ).thenAnswer((_) async => const Right<Failure, int>(1));
          when(() => mockGetAppInfo.call(1)).thenAnswer(
            (_) async =>
                Right<Failure, LocalDrivingLicenseApplicationDetailsReadEntity>(
                  dummyLocalAppDetails,
                ),
          );

          final result = await useCase(1);

          expect(result.isRight(), isTrue);
          final entity = result.fold((_) => null, (e) => e)!;
          expect(entity.testAppointmentEntity, equals(appointment));
          expect(entity.trialNumber, equals(1));
          expect(entity.testEntity, isNull);
          verify(
            () => mockAppointmentsRepo.getTestAppointmentInfoByID(
              testAppointmentID: 1,
            ),
          ).called(1);
          verify(
            () => mockTestRepo.getTotalTrialsPerTest(
              localDLApplicationID: 1,
              testID: 1,
            ),
          ).called(1);
          verify(() => mockGetAppInfo.call(1)).called(1);
          verifyNoMoreInteractions(mockAppointmentsRepo);
          verifyNoMoreInteractions(mockTestRepo);
          verifyNoMoreInteractions(mockGetAppInfo);
        },
      );

      test('success - appointment locked, fetches test info', () async {
        final appointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: true,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final testEntity = TestEntity(
          testID: 5,
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: 'Passed',
          createdByUserId: 1,
        );

        when(
          () => mockAppointmentsRepo.getTestAppointmentInfoByID(
            testAppointmentID: 1,
          ),
        ).thenAnswer(
          (_) async => Right<Failure, TestAppointmentEntity>(appointment),
        );
        when(
          () => mockTestRepo.getTotalTrialsPerTest(
            localDLApplicationID: 1,
            testID: 1,
          ),
        ).thenAnswer((_) async => const Right<Failure, int>(2));
        when(() => mockGetAppInfo.call(1)).thenAnswer(
          (_) async =>
              Right<Failure, LocalDrivingLicenseApplicationDetailsReadEntity>(
                dummyLocalAppDetails,
              ),
        );
        when(
          () => mockTestRepo.getTestIDByTestAppointmentID(testAppointmentID: 1),
        ).thenAnswer((_) async => const Right<Failure, int>(5));
        when(
          () => mockTestRepo.getTestInfoByID(testID: any(named: 'testID')),
        ).thenAnswer((_) async => Right<Failure, TestEntity>(testEntity));

        final result = await useCase(1);

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.testAppointmentEntity, equals(appointment));
        expect(entity.trialNumber, equals(2));
        expect(entity.testEntity, isNotNull);
        expect(entity.testEntity!.testID, equals(5));
        verify(
          () => mockTestRepo.getTestIDByTestAppointmentID(testAppointmentID: 1),
        ).called(1);
        verify(() => mockTestRepo.getTestInfoByID(testID: 5)).called(1);
      });

      test('failure - appointment not found', () async {
        when(
          () => mockAppointmentsRepo.getTestAppointmentInfoByID(
            testAppointmentID: 1,
          ),
        ).thenAnswer(
          (_) async =>
              const Left<Failure, TestAppointmentEntity>(NotFoundFailure()),
        );

        final result = await useCase(1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });

      test('failure - getTotalTrialsPerTest fails', () async {
        final appointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        when(
          () => mockAppointmentsRepo.getTestAppointmentInfoByID(
            testAppointmentID: 1,
          ),
        ).thenAnswer(
          (_) async => Right<Failure, TestAppointmentEntity>(appointment),
        );
        when(
          () => mockTestRepo.getTotalTrialsPerTest(
            localDLApplicationID: 1,
            testID: 1,
          ),
        ).thenAnswer(
          (_) async => const Left<Failure, int>(LocalDatabaseFailure()),
        );
        when(() => mockGetAppInfo.call(1)).thenAnswer(
          (_) async =>
              Right<Failure, LocalDrivingLicenseApplicationDetailsReadEntity>(
                dummyLocalAppDetails,
              ),
        );

        final result = await useCase(1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - getDrivingLicenseApplicationInfoUseCase fails', () async {
        final appointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        when(
          () => mockAppointmentsRepo.getTestAppointmentInfoByID(
            testAppointmentID: 1,
          ),
        ).thenAnswer(
          (_) async => Right<Failure, TestAppointmentEntity>(appointment),
        );
        when(
          () => mockTestRepo.getTotalTrialsPerTest(
            localDLApplicationID: 1,
            testID: 1,
          ),
        ).thenAnswer((_) async => const Right<Failure, int>(1));
        when(() => mockGetAppInfo.call(1)).thenAnswer(
          (_) async =>
              const Left<
                Failure,
                LocalDrivingLicenseApplicationDetailsReadEntity
              >(LocalDatabaseFailure()),
        );

        final result = await useCase(1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test(
        'failure - getTestIDByTestAppointmentID fails when locked',
        () async {
          final appointment = TestAppointmentEntity(
            testAppointmentID: TestAppointmentId(1),
            appointmentDate: DateTime(2024, 1, 1),
            paidFees: 100.0,
            isLocked: true,
            testTypeID: TestTypeId(1),
            localDrLiApplicationID: LocalLicenseAppId(1),
            createdByUserID: UserId(1),
          );

          when(
            () => mockAppointmentsRepo.getTestAppointmentInfoByID(
              testAppointmentID: 1,
            ),
          ).thenAnswer(
            (_) async => Right<Failure, TestAppointmentEntity>(appointment),
          );
          when(
            () => mockTestRepo.getTotalTrialsPerTest(
              localDLApplicationID: 1,
              testID: 1,
            ),
          ).thenAnswer((_) async => const Right<Failure, int>(1));
          when(() => mockGetAppInfo.call(1)).thenAnswer(
            (_) async =>
                Right<Failure, LocalDrivingLicenseApplicationDetailsReadEntity>(
                  dummyLocalAppDetails,
                ),
          );
          when(
            () =>
                mockTestRepo.getTestIDByTestAppointmentID(testAppointmentID: 1),
          ).thenAnswer(
            (_) async => const Left<Failure, int>(NotFoundFailure()),
          );

          final result = await useCase(1);

          expect(result.isLeft(), isTrue);
          expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
        },
      );

      test('failure - getTestInfoByID fails when locked', () async {
        final appointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: true,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        when(
          () => mockAppointmentsRepo.getTestAppointmentInfoByID(
            testAppointmentID: 1,
          ),
        ).thenAnswer(
          (_) async => Right<Failure, TestAppointmentEntity>(appointment),
        );
        when(
          () => mockTestRepo.getTotalTrialsPerTest(
            localDLApplicationID: 1,
            testID: 1,
          ),
        ).thenAnswer((_) async => const Right<Failure, int>(1));
        when(() => mockGetAppInfo.call(1)).thenAnswer(
          (_) async =>
              Right<Failure, LocalDrivingLicenseApplicationDetailsReadEntity>(
                dummyLocalAppDetails,
              ),
        );
        when(
          () => mockTestRepo.getTestIDByTestAppointmentID(testAppointmentID: 1),
        ).thenAnswer((_) async => const Right<Failure, int>(5));
        when(
          () => mockTestRepo.getTestInfoByID(testID: any(named: 'testID')),
        ).thenAnswer(
          (_) async => const Left<Failure, TestEntity>(LocalDatabaseFailure()),
        );

        final result = await useCase(1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });
  });
}
