import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/release_detained_license/domain/entities/release_detained_license_read_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReleaseDetainedLicenseReadEntity', () {
    late DetainLicensesEntity tDetainLicensesEntity;
    late ApplicationTypeEntity tApplicationTypeEntity;
    late LoginEntity tLoginEntity;
    late UserEntity tUserEntity;

    setUp(() {
      tDetainLicensesEntity = DetainLicensesEntity(
        detainLicenseID: 1,
        licenseID: 100,
        fineFees: 50.0,
        detainDate: DateTime(2024, 1, 15),
        isReleased: 0,
        createdByUserID: 5,
        releaseDate: null,
        releasedByUserID: null,
        releasedByApplicationID: null,
      );

      tApplicationTypeEntity = const ApplicationTypeEntity(
        applicationTypeId: 2,
        applicationTypeTitle: 'Release Detained License',
        applicationTypeFees: 30.0,
      );

      tLoginEntity = const LoginEntity(
        userId: 10,
        personId: 20,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );

      tUserEntity = const UserEntity(
        userID: 10,
        personID: 20,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );
    });

    DetainLicensesEntity createDifferentDetain() => DetainLicensesEntity(
          detainLicenseID: 2,
          licenseID: 200,
          fineFees: 75.0,
          detainDate: DateTime(2024, 2, 15),
          isReleased: 1,
          createdByUserID: 10,
          releaseDate: DateTime(2024, 3, 1),
          releasedByUserID: 15,
          releasedByApplicationID: 200,
        );

    const ApplicationTypeEntity differentAppType = ApplicationTypeEntity(
      applicationTypeId: 3,
      applicationTypeTitle: 'Different Type',
      applicationTypeFees: 40.0,
    );

    const LoginEntity differentLogin = LoginEntity(
      userId: 99,
      personId: 88,
      userName: 'different_user',
      password: 'different_pass',
      isActive: false,
    );

    const UserEntity differentUser = UserEntity(
      userID: 99,
      personID: 88,
      userName: 'different_user',
      password: 'different_pass',
      isActive: false,
    );

    DetainLicensesEntity createDifferentDetainEquatable() => DetainLicensesEntity(
          detainLicenseID: 99,
          licenseID: 999,
          fineFees: 100.0,
          detainDate: DateTime(2024, 1, 1),
          isReleased: 0,
          createdByUserID: 1,
          releaseDate: null,
          releasedByUserID: null,
          releasedByApplicationID: null,
        );

    DetainLicensesEntity createNewDetain() => DetainLicensesEntity(
          detainLicenseID: 50,
          licenseID: 500,
          fineFees: 150.0,
          detainDate: DateTime(2024, 5, 1),
          isReleased: 1,
          createdByUserID: 20,
          releaseDate: DateTime(2024, 6, 1),
          releasedByUserID: 25,
          releasedByApplicationID: 500,
        );

    const ApplicationTypeEntity newAppType = ApplicationTypeEntity(
      applicationTypeId: 10,
      applicationTypeTitle: 'New Type',
      applicationTypeFees: 60.0,
    );

    const LoginEntity newLogin = LoginEntity(
      userId: 777,
      personId: 666,
      userName: 'new_user',
      password: 'new_pass',
      isActive: true,
    );

    const UserEntity newUser = UserEntity(
      userID: 111,
      personID: 222,
      userName: 'new_user',
      password: 'new_pass',
      isActive: false,
    );

    DetainLicensesEntity createMultipleUpdateDetain() => DetainLicensesEntity(
          detainLicenseID: 88,
          licenseID: 888,
          fineFees: 200.0,
          detainDate: DateTime(2024, 7, 1),
          isReleased: 1,
          createdByUserID: 30,
          releaseDate: DateTime(2024, 8, 1),
          releasedByUserID: 35,
          releasedByApplicationID: 888,
        );

    const ApplicationTypeEntity multipleUpdateAppType = ApplicationTypeEntity(
      applicationTypeId: 4,
      applicationTypeTitle: 'Updated Type',
      applicationTypeFees: 80.0,
    );

    const LoginEntity multipleUpdateLogin = LoginEntity(
      userId: 333,
      personId: 444,
      userName: 'multi_user',
      password: 'multi_pass',
      isActive: true,
    );

    const UserEntity multipleUpdateUser = UserEntity(
      userID: 555,
      personID: 666,
      userName: 'multi_user',
      password: 'multi_pass',
      isActive: true,
    );

    ReleaseDetainedLicenseReadEntity createEntity({
      DetainLicensesEntity? detainLicensesEntity,
      ApplicationTypeEntity? applicationTypeEntity,
      LoginEntity? loginEntity,
      UserEntity? userEntity,
    }) {
      return ReleaseDetainedLicenseReadEntity(
        detainLicensesEntity: detainLicensesEntity ?? tDetainLicensesEntity,
        applicationTypeEntity: applicationTypeEntity ?? tApplicationTypeEntity,
        loginEntity: loginEntity ?? tLoginEntity,
        userEntity: userEntity ?? tUserEntity,
      );
    }

    group('Object Creation', () {
      test('creates instance with all required properties', () {
        final entity = createEntity();

        expect(entity.detainLicensesEntity, equals(tDetainLicensesEntity));
        expect(entity.applicationTypeEntity, equals(tApplicationTypeEntity));
        expect(entity.loginEntity, equals(tLoginEntity));
        expect(entity.userEntity, equals(tUserEntity));
      });

      test('creates instance with different detainLicensesEntity', () {
        final differentDetain = createDifferentDetain();
        final entity = createEntity(detainLicensesEntity: differentDetain);

        expect(entity.detainLicensesEntity, equals(differentDetain));
      });

      test('creates instance with different applicationTypeEntity', () {
        final entity = createEntity(applicationTypeEntity: differentAppType);

        expect(entity.applicationTypeEntity, equals(differentAppType));
      });

      test('creates instance with different loginEntity', () {
        final entity = createEntity(loginEntity: differentLogin);

        expect(entity.loginEntity, equals(differentLogin));
      });

      test('creates instance with different userEntity', () {
        final entity = createEntity(userEntity: differentUser);

        expect(entity.userEntity, equals(differentUser));
      });
    });

    group('Equatable', () {
      test('returns true when comparing two instances with identical properties', () {
        final entity1 = createEntity();
        final entity2 = createEntity();

        expect(entity1, equals(entity2));
      });

      test('returns false when detainLicensesEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          detainLicensesEntity: createDifferentDetainEquatable(),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when applicationTypeEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          applicationTypeEntity: differentAppType,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when loginEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          loginEntity: differentLogin,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('returns false when userEntity differs', () {
        final entity1 = createEntity();
        final entity2 = createEntity(
          userEntity: differentUser,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = createEntity();

        expect(
          entity.props,
          equals([
            tDetainLicensesEntity,
            tApplicationTypeEntity,
            tLoginEntity,
            tUserEntity,
          ]),
        );
      });
    });

    group('copyWith', () {
      test('returns new instance with updated detainLicensesEntity', () {
        final entity = createEntity();
        final newDetain = createNewDetain();

        final copied = entity.copyWith(detainLicensesEntity: newDetain);

        expect(copied.detainLicensesEntity, equals(newDetain));
        expect(copied.applicationTypeEntity, equals(entity.applicationTypeEntity));
        expect(copied.loginEntity, equals(entity.loginEntity));
        expect(copied.userEntity, equals(entity.userEntity));
      });

      test('returns new instance with updated applicationTypeEntity', () {
        final entity = createEntity();

        final copied = entity.copyWith(applicationTypeEntity: newAppType);

        expect(copied.applicationTypeEntity, equals(newAppType));
        expect(copied.detainLicensesEntity, equals(entity.detainLicensesEntity));
        expect(copied.loginEntity, equals(entity.loginEntity));
        expect(copied.userEntity, equals(entity.userEntity));
      });

      test('returns new instance with updated loginEntity', () {
        final entity = createEntity();

        final copied = entity.copyWith(loginEntity: newLogin);

        expect(copied.loginEntity, equals(newLogin));
        expect(copied.detainLicensesEntity, equals(entity.detainLicensesEntity));
        expect(copied.applicationTypeEntity, equals(entity.applicationTypeEntity));
        expect(copied.userEntity, equals(entity.userEntity));
      });

      test('returns new instance with updated userEntity', () {
        final entity = createEntity();

        final copied = entity.copyWith(userEntity: newUser);

        expect(copied.userEntity, equals(newUser));
        expect(copied.detainLicensesEntity, equals(entity.detainLicensesEntity));
        expect(copied.applicationTypeEntity, equals(entity.applicationTypeEntity));
        expect(copied.loginEntity, equals(entity.loginEntity));
      });

      test('returns new instance with multiple properties updated', () {
        final entity = createEntity();
        final newDetain = createMultipleUpdateDetain();

        final copied = entity.copyWith(
          detainLicensesEntity: newDetain,
          applicationTypeEntity: multipleUpdateAppType,
          loginEntity: multipleUpdateLogin,
          userEntity: multipleUpdateUser,
        );

        expect(copied.detainLicensesEntity, equals(newDetain));
        expect(copied.applicationTypeEntity, equals(multipleUpdateAppType));
        expect(copied.loginEntity, equals(multipleUpdateLogin));
        expect(copied.userEntity, equals(multipleUpdateUser));
      });

      test('preserves unchanged properties when null is passed', () {
        final entity = createEntity();

        final copied = entity.copyWith();

        expect(copied.detainLicensesEntity, equals(entity.detainLicensesEntity));
        expect(copied.applicationTypeEntity, equals(entity.applicationTypeEntity));
        expect(copied.loginEntity, equals(entity.loginEntity));
        expect(copied.userEntity, equals(entity.userEntity));
      });

      test('returns a different instance (not the same object)', () {
        final entity = createEntity();

        final copied = entity.copyWith();

        expect(identical(entity, copied), isFalse);
      });
    });

    group('Computed Properties (Getters)', () {
      group('totalFees', () {
        test('returns sum of fineFees and applicationTypeFees', () {
          final entity = createEntity();

          expect(
            entity.totalFees,
            equals(tDetainLicensesEntity.fineFees + tApplicationTypeEntity.applicationTypeFees),
          );
        });

        test('returns correct sum when detainLicensesEntity.fineFees changes', () {
          final newDetain = DetainLicensesEntity(
            detainLicenseID: 1,
            licenseID: 100,
            fineFees: 100.0,
            detainDate: DateTime(2024, 1, 15),
            isReleased: 0,
            createdByUserID: 5,
            releaseDate: null,
            releasedByUserID: null,
            releasedByApplicationID: null,
          );
          final entity = createEntity(detainLicensesEntity: newDetain);

          expect(
            entity.totalFees,
            equals(newDetain.fineFees + tApplicationTypeEntity.applicationTypeFees),
          );
        });

        test('returns correct sum when applicationTypeEntity.applicationTypeFees changes', () {
          const newAppType = ApplicationTypeEntity(
            applicationTypeId: 2,
            applicationTypeTitle: 'Release Detained License',
            applicationTypeFees: 75.0,
          );
          final entity = createEntity(applicationTypeEntity: newAppType);

          expect(
            entity.totalFees,
            equals(tDetainLicensesEntity.fineFees + newAppType.applicationTypeFees),
          );
        });
      });
    });
  });
}