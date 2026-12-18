import 'package:dvld/features/applications/replace_license/domain/entities/replace_license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReplaceLicenseEntity', () {
    late LicenseEntity tLicenseEntity;
    late LoginEntity tLoginEntity;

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
          issueReason: IssueReason.replacementForLost,
          createdByUserId: 3,
        );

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
          issueReason: IssueReason.replacementForDamaged,
          createdByUserId: 20,
        );

    const LoginEntity multipleUpdateLogin = LoginEntity(
      userId: 111,
      personId: 222,
      userName: 'multi_user',
      password: 'multi_pass',
      isActive: false,
    );

    const LoginEntity differentEquatableLogin = LoginEntity(
      userId: 999,
      personId: 888,
      userName: 'different',
      password: 'different',
      isActive: false,
    );

    ReplaceLicenseEntity createEntity({
      LicenseEntity? licenseEntity,
      LoginEntity? loginEntity,
    }) {
      return ReplaceLicenseEntity(
        licenseEntity: licenseEntity ?? tLicenseEntity,
        loginEntity: loginEntity ?? tLoginEntity,
      );
    }

    group('Object Creation', () {
      test('creates instance with all required properties', () {
        final entity = createEntity();

        expect(entity.licenseEntity, equals(tLicenseEntity));
        expect(entity.loginEntity, equals(tLoginEntity));
      });

      test('creates instance with different license entity', () {
        final differentLicense = createDifferentLicense();
        final entity = createEntity(licenseEntity: differentLicense);

        expect(entity.licenseEntity, equals(differentLicense));
      });

      test('creates instance with different login entity', () {
        final entity = createEntity(loginEntity: differentLogin);

        expect(entity.loginEntity, equals(differentLogin));
      });
    });

    group('Equatable', () {
      test('returns true when comparing two instances with identical properties', () {
        final entity1 = createEntity();
        final entity2 = createEntity();

        expect(entity1, equals(entity2));
      });

      test('returns false when licenseEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          licenseEntity: tLicenseEntity.copyWith(licenseID: 99),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when loginEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          loginEntity: differentEquatableLogin,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = createEntity();

        expect(
          entity.props,
          equals([tLicenseEntity, tLoginEntity]),
        );
      });
    });

    group('copyWith', () {
      test('returns new instance with updated licenseEntity', () {
        final entity = createEntity();
        final newLicense = createNewLicense();

        final copied = entity.copyWith(licenseEntity: newLicense);

        expect(copied.licenseEntity, equals(newLicense));
        expect(copied.loginEntity, equals(entity.loginEntity));
      });

      test('returns new instance with updated loginEntity', () {
        final entity = createEntity();

        final copied = entity.copyWith(loginEntity: newLogin);

        expect(copied.loginEntity, equals(newLogin));
        expect(copied.licenseEntity, equals(entity.licenseEntity));
      });

      test('returns new instance with multiple properties updated', () {
        final entity = createEntity();
        final newLicense = createMultipleUpdateLicense();

        final copied = entity.copyWith(
          licenseEntity: newLicense,
          loginEntity: multipleUpdateLogin,
        );

        expect(copied.licenseEntity, equals(newLicense));
        expect(copied.loginEntity, equals(multipleUpdateLogin));
      });

      test('preserves unchanged properties when null is passed', () {
        final entity = createEntity();

        final copied = entity.copyWith();

        expect(copied.licenseEntity, equals(entity.licenseEntity));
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