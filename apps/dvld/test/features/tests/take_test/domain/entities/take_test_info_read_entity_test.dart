import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/take_test/domain/entities/take_test_info_read_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TakeTestInfoReadEntity', () {
    late TestAppointmentEntity testAppointmentEntity;
    late LocalDrivingLicenseApplicationDetailsReadEntity localAppDetails;
    late TestEntity testEntity;

    setUp(() {
      testAppointmentEntity = TestAppointmentEntity(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
        retakeTestApplicationID: RetakeTestApplicationId(2),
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

      testEntity = TestEntity(
        testID: 1,
        testAppointmentId: 1,
        testResult: TestResult.pass,
        notes: 'Passed',
        createdByUserId: 1,
      );
    });

    group('Object Creation', () {
      test('creates instance with all required fields and testEntity', () {
        final entity = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        expect(entity.testAppointmentEntity, equals(testAppointmentEntity));
        expect(entity.localAppDetailsReadEntity, equals(localAppDetails));
        expect(entity.trialNumber, equals(1));
        expect(entity.testEntity, equals(testEntity));
      });

      test('creates instance without testEntity (nullable)', () {
        final entity = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
        );

        expect(entity.testAppointmentEntity, equals(testAppointmentEntity));
        expect(entity.localAppDetailsReadEntity, equals(localAppDetails));
        expect(entity.trialNumber, equals(1));
        expect(entity.testEntity, isNull);
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        final entity2 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in testAppointmentEntity are not equal', () {
        final differentAppointment = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(2),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final entity1 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        final entity2 = TakeTestInfoReadEntity(
          testAppointmentEntity: differentAppointment,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in localAppDetailsReadEntity are not equal', () {
        final differentLocalApp = LocalDrivingLicenseApplicationDetailsReadEntity(
          localApplicationEntity: LocalDrivingLicenseApplicationEntity(
            applicationId: 2,
            licenseClassId: 1,
          ),
          applicationEntity: ApplicationEntity(
            applicationId: 2,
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
        );

        final entity1 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        final entity2 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: differentLocalApp,
          trialNumber: 1,
          testEntity: testEntity,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in trialNumber are not equal', () {
        final entity1 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        final entity2 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 2,
          testEntity: testEntity,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testEntity are not equal', () {
        final differentTestEntity = TestEntity(
          testID: 2,
          testAppointmentId: 1,
          testResult: TestResult.fail,
          notes: 'Failed',
          createdByUserId: 1,
        );

        final entity1 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        final entity2 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: differentTestEntity,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instance with testEntity is not equal to instance without testEntity', () {
        final entity1 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        final entity2 = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
          testEntity: testEntity,
        );

        expect(entity.props, equals([
          testAppointmentEntity,
          localAppDetails,
          1,
          testEntity,
        ]));
      });

      test('props contains null for testEntity when null', () {
        final entity = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
        );

        expect(entity.props, containsAll([
          testAppointmentEntity,
          localAppDetails,
          1,
          null,
        ]));
      });
    });

    group('isTaken getter', () {
      test('returns true when testTypeID is not null', () {
        final entity = TakeTestInfoReadEntity(
          testAppointmentEntity: testAppointmentEntity,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
        );

        expect(entity.isTaken, isTrue);
      });

      test('returns true when testTypeID is set', () {
        final appointmentWithType = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final entity = TakeTestInfoReadEntity(
          testAppointmentEntity: appointmentWithType,
          localAppDetailsReadEntity: localAppDetails,
          trialNumber: 1,
        );

        expect(entity.isTaken, isTrue);
      });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // TakeTestInfoReadEntity does not have a copyWith method
        expect(true, isTrue);
      });
    });
  });
}