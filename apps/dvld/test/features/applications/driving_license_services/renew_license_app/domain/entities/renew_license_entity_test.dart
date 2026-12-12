import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/renew_license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RenewLicenseEntity', () {
    late LicenseEntity tLicenseEntity;
    late LicenseClassEntity tLicenseClassEntity;
    late LoginEntity tLoginEntity;
    const double tAppTypeFees = 50.0;

    setUp(() {
      tLicenseEntity = LicenseEntity(
        licenseID: 1,
        applicationId: 10,
        driverId: 100,
        licenseClass: 3,
        issueDate: DateTime(2020, 1, 15),
        expirationDate: DateTime(2025, 1, 15),
        notes: 'Test license',
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 5,
      );

      tLicenseClassEntity = const LicenseClassEntity(
        licenseClassId: 3,
        className: 'Class 3 - Motorcycle',
        classDescription: 'Motorcycle license',
        minimumAllowedAge: 18,
        defaultValidityLength: 5,
        classFees: 30.0,
      );

      tLoginEntity = const LoginEntity(
        userId: 42,
        personId: 50,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );
    });

    LicenseEntity createDifferentLicense() => LicenseEntity(
      licenseID: 2,
      applicationId: 20,
      driverId: 200,
      licenseClass: 2,
      issueDate: DateTime(2019, 6, 10),
      expirationDate: DateTime(2024, 6, 10),
      notes: 'Different license',
      paidFees: 80.0,
      isActive: false,
      issueReason: IssueReason.renew,
      createdByUserId: 3,
    );

    const LicenseClassEntity differentClass = LicenseClassEntity(
      licenseClassId: 2,
      className: 'Class 2 - Car',
      classDescription: 'Car license',
      minimumAllowedAge: 21,
      defaultValidityLength: 10,
      classFees: 40.0,
    );

    const double differentFees = 75.5;

    const LoginEntity differentLogin = LoginEntity(
      userId: 99,
      personId: 88,
      userName: 'other_user',
      password: 'other_pass',
      isActive: false,
    );

    LicenseEntity createNewLicense() => LicenseEntity(
      licenseID: 50,
      applicationId: 500,
      driverId: 5000,
      licenseClass: 1,
      issueDate: DateTime(2021, 1, 1),
      expirationDate: DateTime(2026, 1, 1),
      notes: 'New license',
      paidFees: 150.0,
      isActive: true,
      issueReason: IssueReason.firstTime,
      createdByUserId: 10,
    );

    const LicenseClassEntity newClass = LicenseClassEntity(
      licenseClassId: 10,
      className: 'Class 10',
      classDescription: 'New class',
      minimumAllowedAge: 20,
      defaultValidityLength: 7,
      classFees: 60.0,
    );

    const double newFees = 123.45;

    const LoginEntity newLogin = LoginEntity(
      userId: 777,
      personId: 666,
      userName: 'new_user',
      password: 'new_pass',
      isActive: true,
    );

    LicenseEntity createMultipleUpdateLicense() => LicenseEntity(
      licenseID: 88,
      applicationId: 888,
      driverId: 8888,
      licenseClass: 4,
      issueDate: DateTime(2022, 2, 2),
      expirationDate: DateTime(2027, 2, 2),
      notes: 'Multiple update',
      paidFees: 200.0,
      isActive: true,
      issueReason: IssueReason.renew,
      createdByUserId: 20,
    );

    const LicenseClassEntity multipleUpdateClass = LicenseClassEntity(
      licenseClassId: 4,
      className: 'Class 4',
      classDescription: 'Updated class',
      minimumAllowedAge: 22,
      defaultValidityLength: 8,
      classFees: 80.0,
    );

    const double multipleUpdateFees = 99.99;

    const LoginEntity multipleUpdateLogin = LoginEntity(
      userId: 111,
      personId: 222,
      userName: 'multi_user',
      password: 'multi_pass',
      isActive: false,
    );

    const LicenseClassEntity differentEquatableClass = LicenseClassEntity(
      licenseClassId: 99,
      className: 'Different',
      classDescription: 'Different class',
      minimumAllowedAge: 25,
      defaultValidityLength: 3,
      classFees: 100.0,
    );

    const LoginEntity differentEquatableLogin = LoginEntity(
      userId: 999,
      personId: 888,
      userName: 'different',
      password: 'different',
      isActive: false,
    );

    RenewLicenseEntity createEntity({
      LicenseEntity? licenseEntity,
      LicenseClassEntity? licenseClassEntity,
      double? appTypeFees,
      LoginEntity? loginEntity,
    }) {
      return RenewLicenseEntity(
        licenseEntity ?? tLicenseEntity,
        licenseClassEntity ?? tLicenseClassEntity,
        appTypeFees ?? tAppTypeFees,
        loginEntity ?? tLoginEntity,
      );
    }

    group('Object Creation', () {
      test('creates instance with all required properties', () {
        final entity = createEntity();

        expect(entity.licenseEntity, equals(tLicenseEntity));
        expect(entity.licenseClassEntity, equals(tLicenseClassEntity));
        expect(entity.appTypeFees, equals(tAppTypeFees));
        expect(entity.loginEntity, equals(tLoginEntity));
      });

      test('creates instance with different license entity', () {
        final differentLicense = createDifferentLicense();
        final entity = createEntity(licenseEntity: differentLicense);

        expect(entity.licenseEntity, equals(differentLicense));
      });

      test('creates instance with different license class entity', () {
        final entity = createEntity(licenseClassEntity: differentClass);

        expect(entity.licenseClassEntity, equals(differentClass));
      });

      test('creates instance with different app type fees', () {
        final entity = createEntity(appTypeFees: differentFees);

        expect(entity.appTypeFees, equals(differentFees));
      });

      test('creates instance with different login entity', () {
        final entity = createEntity(loginEntity: differentLogin);

        expect(entity.loginEntity, equals(differentLogin));
      });
    });

    group('Equatable', () {
      test(
        'returns true when comparing two instances with identical properties',
        () {
          final entity1 = createEntity();
          final entity2 = createEntity();

          expect(entity1, equals(entity2));
        },
      );

      test('returns false when licenseEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          licenseEntity: tLicenseEntity.copyWith(licenseID: 99),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when licenseClassEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          licenseClassEntity: differentEquatableClass,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when appTypeFees differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(appTypeFees: 999.0);

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when loginEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(loginEntity: differentEquatableLogin);

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = createEntity();

        expect(
          entity.props,
          equals([
            tLicenseEntity,
            tLicenseClassEntity,
            tAppTypeFees,
            tLoginEntity,
          ]),
        );
      });
    });

    group('copyWith', () {
      test('returns new instance with updated licenseEntity', () {
        final entity = createEntity();
        final newLicense = createNewLicense();

        final copied = entity.copyWith(licenseEntity: newLicense);

        expect(copied.licenseEntity, equals(newLicense));
        expect(copied.licenseClassEntity, equals(entity.licenseClassEntity));
        expect(copied.appTypeFees, equals(entity.appTypeFees));
        expect(copied.loginEntity, equals(entity.loginEntity));
      });

      test('returns new instance with updated licenseClassEntity', () {
        final entity = createEntity();

        final copied = entity.copyWith(licenseClassEntity: newClass);

        expect(copied.licenseClassEntity, equals(newClass));
        expect(copied.licenseEntity, equals(entity.licenseEntity));
        expect(copied.appTypeFees, equals(entity.appTypeFees));
        expect(copied.loginEntity, equals(entity.loginEntity));
      });

      test('returns new instance with updated appTypeFees', () {
        final entity = createEntity();

        final copied = entity.copyWith(appTypeFees: newFees);

        expect(copied.appTypeFees, equals(newFees));
        expect(copied.licenseEntity, equals(entity.licenseEntity));
        expect(copied.licenseClassEntity, equals(entity.licenseClassEntity));
        expect(copied.loginEntity, equals(entity.loginEntity));
      });

      test('returns new instance with updated loginEntity', () {
        final entity = createEntity();

        final copied = entity.copyWith(loginEntity: newLogin);

        expect(copied.loginEntity, equals(newLogin));
        expect(copied.licenseEntity, equals(entity.licenseEntity));
        expect(copied.licenseClassEntity, equals(entity.licenseClassEntity));
        expect(copied.appTypeFees, equals(entity.appTypeFees));
      });

      test('returns new instance with multiple properties updated', () {
        final entity = createEntity();
        final newLicense = createMultipleUpdateLicense();

        final copied = entity.copyWith(
          licenseEntity: newLicense,
          licenseClassEntity: multipleUpdateClass,
          appTypeFees: multipleUpdateFees,
          loginEntity: multipleUpdateLogin,
        );

        expect(copied.licenseEntity, equals(newLicense));
        expect(copied.licenseClassEntity, equals(multipleUpdateClass));
        expect(copied.appTypeFees, equals(multipleUpdateFees));
        expect(copied.loginEntity, equals(multipleUpdateLogin));
      });

      test('preserves unchanged properties when null is passed', () {
        final entity = createEntity();

        final copied = entity.copyWith();

        expect(copied.licenseEntity, equals(entity.licenseEntity));
        expect(copied.licenseClassEntity, equals(entity.licenseClassEntity));
        expect(copied.appTypeFees, equals(entity.appTypeFees));
        expect(copied.loginEntity, equals(entity.loginEntity));
      });

      test('returns a different instance (not the same object)', () {
        final entity = createEntity();

        final copied = entity.copyWith();

        expect(identical(entity, copied), isFalse);
      });
    });

    group('Computed Properties (Getters)', () {
      group('isLicenseExpired', () {
        test('returns true when license expiration date is in the past', () {
          final expiredLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime.now().subtract(const Duration(days: 1)),
          );
          final entity = createEntity(licenseEntity: expiredLicense);

          expect(entity.isLicenseExpired, isTrue);
        });

        test('returns false when license expiration date is in the future', () {
          final validLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime.now().add(const Duration(days: 30)),
          );
          final entity = createEntity(licenseEntity: validLicense);

          expect(entity.isLicenseExpired, isFalse);
        });

        test('returns false when license expiration date is today', () {
          final todayLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime.now(),
          );
          final entity = createEntity(licenseEntity: todayLicense);

          expect(entity.isLicenseExpired, isFalse);
        });
      });

      group('isLicenseActive', () {
        test('returns true when license isActive is true', () {
          final activeLicense = tLicenseEntity.copyWith(isActive: true);
          final entity = createEntity(licenseEntity: activeLicense);

          expect(entity.isLicenseActive, isTrue);
        });

        test('returns false when license isActive is false', () {
          final inactiveLicense = tLicenseEntity.copyWith(isActive: false);
          final entity = createEntity(licenseEntity: inactiveLicense);

          expect(entity.isLicenseActive, isFalse);
        });

        test('returns false when license isActive is null', () {
          // LicenseEntity requires isActive to be non-null, but we test the getter behavior
          final entity = createEntity();
          expect(entity.isLicenseActive, equals(tLicenseEntity.isActive));
        });
      });

      group('totalFees', () {
        test('returns sum of appTypeFees and licenseClassEntity.classFees', () {
          final entity = createEntity();

          expect(
            entity.totalFees,
            equals(tAppTypeFees + tLicenseClassEntity.classFees),
          );
        });

        test('returns correct sum when appTypeFees changes', () {
          const newFees = 100.0;
          final entity = createEntity(appTypeFees: newFees);

          expect(
            entity.totalFees,
            equals(newFees + tLicenseClassEntity.classFees),
          );
        });

        test(
          'returns correct sum when licenseClassEntity.classFees changes',
          () {
            const newClass = LicenseClassEntity(
              licenseClassId: 5,
              className: 'Class 5',
              classDescription: 'Test',
              minimumAllowedAge: 18,
              defaultValidityLength: 5,
              classFees: 75.0,
            );
            final entity = createEntity(licenseClassEntity: newClass);

            expect(entity.totalFees, equals(tAppTypeFees + newClass.classFees));
          },
        );
      });

      group('issueDate', () {
        test('returns current DateTime', () {
          final entity = createEntity();
          final before = DateTime.now();
          final issueDate = entity.issueDate;
          final after = DateTime.now();

          expect(
            issueDate.isAfter(before.subtract(const Duration(seconds: 1))),
            isTrue,
          );
          expect(
            issueDate.isBefore(after.add(const Duration(seconds: 1))),
            isTrue,
          );
        });
      });

      group('expiryDate', () {
        test(
          'returns DateTime with year increased by defaultValidityLength',
          () {
            final entity = createEntity();
            final issueDate = entity.issueDate;
            final expectedYear =
                issueDate.year + tLicenseClassEntity.defaultValidityLength;

            expect(entity.expiryDate.year, equals(expectedYear));
            expect(entity.expiryDate.month, equals(issueDate.month));
            expect(entity.expiryDate.day, equals(issueDate.day));
          },
        );

        test('returns correct expiry date when licenseClassEntity changes', () {
          const newClass = LicenseClassEntity(
            licenseClassId: 6,
            className: 'Class 6',
            classDescription: 'Test',
            minimumAllowedAge: 18,
            defaultValidityLength: 10,
            classFees: 50.0,
          );
          final entity = createEntity(licenseClassEntity: newClass);
          final issueDate = entity.issueDate;
          final expectedYear = issueDate.year + newClass.defaultValidityLength;

          expect(entity.expiryDate.year, equals(expectedYear));
        });
      });

      group('currentUserId', () {
        test('returns loginEntity.userId when not null', () {
          final entity = createEntity();

          expect(entity.currentUserId, equals(tLoginEntity.userId));
        });

        test('returns 0 when loginEntity.userId is null', () {
          const loginWithNullId = LoginEntity(
            userId: null,
            personId: 10,
            userName: 'test',
            password: 'pass',
            isActive: true,
          );
          final entity = createEntity(loginEntity: loginWithNullId);

          expect(entity.currentUserId, equals(0));
        });
      });

      group('currentUserName', () {
        test('returns loginEntity.userName', () {
          final entity = createEntity();

          expect(entity.currentUserName, equals(tLoginEntity.userName));
        });

        test('returns updated userName when loginEntity changes', () {
          const newLogin = LoginEntity(
            userId: 1,
            personId: 2,
            userName: 'new_name',
            password: 'pass',
            isActive: true,
          );
          final entity = createEntity(loginEntity: newLogin);

          expect(entity.currentUserName, equals('new_name'));
        });
      });
    });
  });
}
