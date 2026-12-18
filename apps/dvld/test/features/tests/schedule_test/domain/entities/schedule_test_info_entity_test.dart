import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_constraints.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_info_entity.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleTestInfoEntity', () {
    late LocalDrivingLicenseApplicationDetailsReadEntity localAppDetails;
    late LoginEntity loginEntity;
    late ScheduleConstraint constraint;

    setUp(() {
      loginEntity = const LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'user',
        password: 'pass',
        isActive: true,
      );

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

      localAppDetails = LocalDrivingLicenseApplicationDetailsReadEntity(
        localApplicationEntity: localApplicationEntity,
        applicationEntity: applicationEntity,
        licenseClassEntity: licenseClassEntity,
        personEntity: personEntity,
        applicationTypeEntity: applicationTypeEntity,
        userEntity: userEntity,
        passedTestsCount: 0,
      );

      constraint = const NoConstraintViolated();
    });

    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity.localApplicationDetailsReadEntity, equals(localAppDetails));
        expect(entity.trialNumber, equals(1));
        expect(entity.testFees, equals(50.0));
        expect(entity.retakeFees, equals(20.0));
        expect(entity.constraint, equals(constraint));
        expect(entity.scheduleTestCreationMode, equals(ScheduleTestCreationMode.firstTime));
        expect(entity.mode, equals(ScheduleMode.addNew));
        expect(entity.testAppointment, isNull);
        expect(entity.testType, isNull);
        expect(entity.loginEntity, isNull);
      });

      test('creates instance with all optional fields', () {
        final testAppointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );
        final testType = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision',
          testTypeDescription: 'Vision test',
          testTypeFees: 50.0,
        );
        final customLogin = LoginEntity(
          userId: 2,
          personId: 2,
          userName: 'admin',
          password: 'pass',
          isActive: true,
        );
        final customMode = ScheduleMode.update;
        final customCreationMode = ScheduleTestCreationMode.retake;
        final customConstraint = const ActiveAppointmentExistsConstraint();

        final entity = ScheduleTestInfoEntity(
          testAppointment: testAppointment,
          testType: testType,
          loginEntity: customLogin,
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 2,
          testFees: 60.0,
          retakeFees: 25.0,
          scheduleTestCreationMode: customCreationMode,
          mode: customMode,
          constraint: customConstraint,
        );

        expect(entity.testAppointment, equals(testAppointment));
        expect(entity.testType, equals(testType));
        expect(entity.loginEntity, equals(customLogin));
        expect(entity.scheduleTestCreationMode, equals(customCreationMode));
        expect(entity.mode, equals(customMode));
        expect(entity.constraint, equals(customConstraint));
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        final entity2 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in trialNumber are not equal', () {
        final entity1 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        final entity2 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 2,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testFees are not equal', () {
        final entity1 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        final entity2 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 60.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in constraint are not equal', () {
        final entity1 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        final entity2 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: const ActiveAppointmentExistsConstraint(),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testAppointment are not equal', () {
        final testAppointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final entity1 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
          testAppointment: testAppointment,
        );

        final entity2 = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = ScheduleTestInfoEntity(
          testAppointment: TestAppointmentEntity(
            testAppointmentID: TestAppointmentId(1),
            appointmentDate: DateTime(2024, 1, 1),
            paidFees: 100.0,
            isLocked: false,
            testTypeID: TestTypeId(1),
            localDrLiApplicationID: LocalLicenseAppId(1),
            createdByUserID: UserId(1),
          ),
          testType: TestTypeEntity(
            testTypeId: 1,
            testTypeTitle: 'Vision',
            testTypeDescription: 'Vision test',
            testTypeFees: 50.0,
          ),
          loginEntity: const LoginEntity(
            userId: 1,
            personId: 1,
            userName: 'user',
            password: 'pass',
            isActive: true,
          ),
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          scheduleTestCreationMode: ScheduleTestCreationMode.firstTime,
          mode: ScheduleMode.addNew,
          constraint: constraint,
        );

        expect(entity.props.length, equals(10));
        expect(entity.props, equals([
          entity.testAppointment,
          entity.testType,
          entity.loginEntity,
          entity.localApplicationDetailsReadEntity,
          entity.scheduleTestCreationMode,
          entity.mode,
          entity.constraint,
          entity.trialNumber,
          entity.testFees,
          entity.retakeFees,
        ]));
      });
    });

    group('totalFees getter', () {
      test('returns sum of testFees and retakeFees', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity.totalFees, equals(70.0));
      });

      test('returns correct sum for different values', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 100.0,
          retakeFees: 50.0,
          constraint: constraint,
        );

        expect(entity.totalFees, equals(150.0));
      });
    });

    group('canSchedule getter', () {
      test('returns true when constraint is NoConstraintViolated', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: const NoConstraintViolated(),
        );

        expect(entity.canSchedule, isTrue);
      });

      test('returns false when constraint is ActiveAppointmentExistsConstraint', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: const ActiveAppointmentExistsConstraint(),
        );

        expect(entity.canSchedule, isFalse);
      });

      test('returns false when constraint is AppointmentLockedConstraint', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: const AppointmentLockedConstraint(),
        );

        expect(entity.canSchedule, isFalse);
      });

      test('returns false when constraint is PrerequisiteTestNotPassedConstraint', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: const PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision),
        );

        expect(entity.canSchedule, isFalse);
      });
    });

    group('currentUserId getter', () {
      test('returns userId from loginEntity when present', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
          loginEntity: const LoginEntity(userId: 42, personId: 1, userName: 'user', password: 'pass', isActive: true),
        );

        expect(entity.currentUserId, equals(42));
      });

      test('returns 0 when loginEntity is null', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        expect(entity.currentUserId, equals(0));
      });

      test('returns 0 when loginEntity userId is null', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
          loginEntity: const LoginEntity(personId: 1, userName: 'user', password: 'pass', isActive: true),
        );

        expect(entity.currentUserId, equals(0));
      });
    });

    group('copyWith', () {
      test('updates single property', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        final updated = entity.copyWith(trialNumber: 5);

        expect(updated.trialNumber, equals(5));
        expect(updated.testFees, equals(50.0));
        expect(updated.retakeFees, equals(20.0));
        expect(updated.constraint, equals(constraint));
        expect(updated.localApplicationDetailsReadEntity, equals(localAppDetails));
      });

      test('updates multiple properties', () {
        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
        );

        final updated = entity.copyWith(
          trialNumber: 5,
          testFees: 100.0,
          constraint: const ActiveAppointmentExistsConstraint(),
        );

        expect(updated.trialNumber, equals(5));
        expect(updated.testFees, equals(100.0));
        expect(updated.retakeFees, equals(20.0));
        expect(updated.constraint, isA<ActiveAppointmentExistsConstraint>());
      });

      test('preserves unchanged properties', () {
        final testAppointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
          testAppointment: testAppointment,
        );

        final updated = entity.copyWith(trialNumber: 2);

        expect(updated.testAppointment, equals(testAppointment));
      });

      test('copyWith uses ?? so null testAppointment retains original value', () {
        final testAppointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final entity = ScheduleTestInfoEntity(
          localApplicationDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testFees: 50.0,
          retakeFees: 20.0,
          constraint: constraint,
          testAppointment: testAppointment,
        );

        // copyWith uses ?? which treats null as "not provided"
        // so passing null for testAppointment will keep the original value
        final updated = entity.copyWith(testAppointment: null);

        expect(updated.testAppointment, equals(testAppointment));
      });
    });
  });
}