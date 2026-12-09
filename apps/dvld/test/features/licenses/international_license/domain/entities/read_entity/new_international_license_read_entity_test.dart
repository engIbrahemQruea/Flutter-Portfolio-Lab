import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/new_international_license_read_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NewInternationalLicenseReadEntity', () {
    late LoginEntity dummyLogin;
    late ApplicationTypeEntity dummyApplicationType;

    setUp(() {
      dummyLogin = LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'john_doe',
        password: 'pass',
        isActive: true,
      );

      dummyApplicationType = ApplicationTypeEntity(
        applicationTypeId: 1,
        applicationTypeTitle: 'International License',
        applicationTypeFees: 100.0,
      );
    });

    group('NewInternationalLicenseReadEntity', () {
      group('Object Creation', () {
        test('creates instance with all required fields', () {
          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
          );

          expect(entity.loginEntity, isNotNull);
          expect(entity.applicationTypeEntity, isNotNull);
          expect(entity.applicationDate, equals(DateTime(2024, 1, 1)));
          expect(entity.issueDate, equals(DateTime(2024, 1, 1)));
          // expirationDate is calculated from issueDate + 1 year
          expect(entity.expirationDate, equals(DateTime(2025, 1, 1)));
        });

        test('uses default dates when not provided', () {
          final before = DateTime.now();
          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
          );
          final after = DateTime.now();

          expect(entity.applicationDate.millisecondsSinceEpoch, greaterThanOrEqualTo(before.millisecondsSinceEpoch));
          expect(entity.applicationDate.millisecondsSinceEpoch, lessThanOrEqualTo(after.millisecondsSinceEpoch));
          expect(entity.issueDate.millisecondsSinceEpoch, greaterThanOrEqualTo(before.millisecondsSinceEpoch));
          expect(entity.issueDate.millisecondsSinceEpoch, lessThanOrEqualTo(after.millisecondsSinceEpoch));
          // expirationDate is calculated as issueDate + 1 year
          expect(entity.expirationDate.millisecondsSinceEpoch, greaterThan(before.millisecondsSinceEpoch));
        });

        test('uses provided dates when given', () {
          final customAppDate = DateTime(2024, 6, 15);
          final customIssueDate = DateTime(2024, 7, 1);

          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: customAppDate,
            issueDate: customIssueDate,
            // expirationDate is calculated from issueDate, so it will be 2025-07-01
          );

          expect(entity.applicationDate, equals(DateTime(2024, 6, 15)));
          expect(entity.issueDate, equals(DateTime(2024, 7, 1)));
          // expirationDate is calculated from issueDate + 1 year
          expect(entity.expirationDate, equals(DateTime(2025, 7, 1)));
        });
      });

      group('Equatable', () {
        test('two instances with identical properties are equal', () {
          final entity1 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
          );

          final entity2 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
          );

          expect(entity1, equals(entity2));
        });

        test('instances differing in loginEntity are not equal', () {
          final entity1 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
          );

          final entity2 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 2,
              personId: 2,
              userName: 'jane_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
          );

          expect(entity1, isNot(equals(entity2)));
        });

        test('instances differing in applicationTypeEntity are not equal', () {
          final entity1 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
          );

          final entity2 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 2,
              applicationTypeTitle: 'Local License',
              applicationTypeFees: 50.0,
            ),
          );

          expect(entity1, isNot(equals(entity2)));
        });

        test('instances differing in applicationDate are not equal', () {
          final entity1 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
          );

          final entity2 = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 6, 15),
          );

          expect(entity1, isNot(equals(entity2)));
        });

        test('props contains all properties in correct order', () {
          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
          );

          expect(entity.props, equals([
            entity.loginEntity,
            entity.applicationTypeEntity,
            DateTime(2024, 1, 1),
            DateTime(2024, 1, 1),
            DateTime(2025, 1, 1),
          ]));
        });
      });

      group('copyWith', () {
        test('returns new instance with updated loginEntity', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          final updatedLogin = LoginEntity(
            userId: 2,
            personId: 2,
            userName: 'jane_doe',
            password: 'newpass',
            isActive: true,
          );

          final updated = original.copyWith(loginEntity: updatedLogin);

          expect(updated.loginEntity, equals(updatedLogin));
          expect(updated.applicationTypeEntity, equals(original.applicationTypeEntity));
          expect(updated.applicationDate, equals(original.applicationDate));
          expect(updated.issueDate, equals(original.issueDate));
          expect(updated.expirationDate, equals(original.expirationDate));
        });

        test('returns new instance with updated applicationTypeEntity', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          final updatedAppType = ApplicationTypeEntity(
            applicationTypeId: 2,
            applicationTypeTitle: 'Local License',
            applicationTypeFees: 50.0,
          );

          final updated = original.copyWith(applicationTypeEntity: updatedAppType);

          expect(updated.applicationTypeEntity, equals(updatedAppType));
          expect(updated.loginEntity, equals(original.loginEntity));
          expect(updated.applicationDate, equals(original.applicationDate));
          expect(updated.issueDate, equals(original.issueDate));
          expect(updated.expirationDate, equals(original.expirationDate));
        });

        test('returns new instance with updated applicationDate', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          final updated = original.copyWith(applicationDate: DateTime(2024, 6, 15));

          expect(updated.applicationDate, equals(DateTime(2024, 6, 15)));
          expect(updated.issueDate, equals(original.issueDate));
          expect(updated.expirationDate, equals(original.expirationDate));
        });

        test('returns new instance with updated issueDate', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          final updated = original.copyWith(issueDate: DateTime(2024, 7, 1));

          expect(updated.issueDate, equals(DateTime(2024, 7, 1)));
          // expirationDate is recalculated from issueDate
          expect(updated.expirationDate, equals(DateTime(2025, 7, 1)));
          expect(updated.applicationDate, equals(original.applicationDate));
        });

        test('returns new instance with updated expirationDate (ignored, recalculated from issueDate)', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          // expirationDate is recalculated from issueDate in copyWith
          final updated = original.copyWith(expirationDate: DateTime(2035, 1, 1));

          // expirationDate is recalculated from issueDate, so it should be 2025-01-01
          expect(updated.expirationDate, equals(DateTime(2025, 1, 1)));
          expect(updated.applicationDate, equals(original.applicationDate));
          expect(updated.issueDate, equals(original.issueDate));
        });

        test('returns new instance with multiple fields updated', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          final updated = original.copyWith(
            loginEntity: LoginEntity(
              userId: 2,
              personId: 2,
              userName: 'jane_doe',
              password: 'newpass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 2,
              applicationTypeTitle: 'Local License',
              applicationTypeFees: 50.0,
            ),
            applicationDate: DateTime(2024, 6, 15),
            issueDate: DateTime(2024, 7, 1),
            expirationDate: DateTime(2035, 1, 1),
          );

          expect(updated.loginEntity.userId, equals(2));
          expect(updated.loginEntity.userName, equals('jane_doe'));
          expect(updated.applicationTypeEntity.applicationTypeId, equals(2));
          expect(updated.applicationTypeEntity.applicationTypeTitle, equals('Local License'));
          expect(updated.applicationDate, equals(DateTime(2024, 6, 15)));
          expect(updated.issueDate, equals(DateTime(2024, 7, 1)));
          // expirationDate is recalculated from issueDate
          expect(updated.expirationDate, equals(DateTime(2025, 7, 1)));
        });

        test('returns same instance when no fields provided', () {
          final original = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
            applicationDate: DateTime(2024, 1, 1),
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2025, 1, 1),
          );

          final copied = original.copyWith();

          expect(copied, equals(original));
        });
      });

      group('Getters', () {
        test('currentUserId returns loginEntity.userId', () {
          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 42,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
          );

          expect(entity.currentUserId, equals(42));
        });

        test('currentUserName returns loginEntity.userName', () {
          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 100.0,
            ),
          );

          expect(entity.currentUserName, equals('john_doe'));
        });

        test('currentFees returns applicationTypeEntity.applicationTypeFees', () {
          final entity = NewInternationalLicenseReadEntity(
            loginEntity: LoginEntity(
              userId: 1,
              personId: 1,
              userName: 'john_doe',
              password: 'pass',
              isActive: true,
            ),
            applicationTypeEntity: ApplicationTypeEntity(
              applicationTypeId: 1,
              applicationTypeTitle: 'International License',
              applicationTypeFees: 150.0,
            ),
          );

          expect(entity.currentFees, equals(150.0));
        });
      });
    });
  });
}