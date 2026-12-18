import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LicenseEntity', () {
    late LicenseEntity licenseEntity;

    setUp(() {
      licenseEntity = LicenseEntity(
        licenseID: 1,
        applicationId: 10,
        driverId: 5,
        licenseClass: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        notes: 'Test license',
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 1,
      );
    });

    group('Object Creation', () {
      test('creates instance with all required fields', () {
        expect(licenseEntity.licenseID, equals(1));
        expect(licenseEntity.applicationId, equals(10));
        expect(licenseEntity.driverId, equals(5));
        expect(licenseEntity.licenseClass, equals(1));
        expect(licenseEntity.issueDate, equals(DateTime(2024, 1, 1)));
        expect(licenseEntity.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(licenseEntity.notes, equals('Test license'));
        expect(licenseEntity.paidFees, equals(100.0));
        expect(licenseEntity.isActive, equals(true));
        expect(licenseEntity.issueReason, equals(IssueReason.firstTime));
        expect(licenseEntity.createdByUserId, equals(1));
      });

      test('creates instance with null licenseID', () {
        final entity = LicenseEntity(
          licenseID: null,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(entity.licenseID, isNull);
      });

      test('creates instance with null notes', () {
        final entity = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(entity.notes, isNull);
      });
    });

    group('isLicenseExpired getter', () {
      test('returns true when expirationDate is before now', () {
        final expiredEntity = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2020, 1, 1),
          expirationDate: DateTime(2022, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(expiredEntity.isLicenseExpired, isTrue);
      });

      test('returns false when expirationDate is after now', () {
        expect(licenseEntity.isLicenseExpired, isFalse);
      });

      test('returns true when expirationDate is today (before now)', () {
        final todayEntity = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime.now().add(const Duration(hours: 1)), // in the future but today
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        // Since expirationDate is in the future (even if just 1 hour), it should not be expired
        // But if we set it to just passed, it should be expired
        final pastEntity = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime.now().subtract(const Duration(hours: 1)), // 1 hour ago
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(pastEntity.isLicenseExpired, isTrue);
      });
    });

    group('copyWith', () {
      test('returns new instance with updated licenseID', () {
        final updated = licenseEntity.copyWith(licenseID: 5);

        expect(updated.licenseID, equals(5));
        expect(updated.applicationId, equals(licenseEntity.applicationId));
        expect(updated.driverId, equals(licenseEntity.driverId));
      });

      test('returns new instance with updated applicationId', () {
        final updated = licenseEntity.copyWith(applicationId: 20);

        expect(updated.applicationId, equals(20));
        expect(updated.licenseID, equals(licenseEntity.licenseID));
      });

      test('returns new instance with updated expirationDate', () {
        final newExpiration = DateTime(2035, 1, 1);
        final updated = licenseEntity.copyWith(expirationDate: newExpiration);

        expect(updated.expirationDate, equals(newExpiration));
      });

      test('returns new instance with updated issueReason', () {
        final updated = licenseEntity.copyWith(issueReason: IssueReason.renew);

        expect(updated.issueReason, equals(IssueReason.renew));
      });

      test('returns new instance with updated notes', () {
        final updated = licenseEntity.copyWith(notes: 'Updated notes');

        expect(updated.notes, equals('Updated notes'));
      });

      test('returns new instance with null notes (?? keeps original)', () {
        final updated = licenseEntity.copyWith(notes: null);

        // copyWith uses ?? so null means "keep original"
        expect(updated.notes, equals('Test license'));
      });

      test('preserves unchanged properties', () {
        final updated = licenseEntity.copyWith(licenseID: 5);

        expect(updated.applicationId, equals(licenseEntity.applicationId));
        expect(updated.driverId, equals(licenseEntity.driverId));
        expect(updated.licenseClass, equals(licenseEntity.licenseClass));
        expect(updated.issueDate, equals(licenseEntity.issueDate));
        expect(updated.expirationDate, equals(licenseEntity.expirationDate));
        expect(updated.notes, equals(licenseEntity.notes));
        expect(updated.paidFees, equals(licenseEntity.paidFees));
        expect(updated.isActive, equals(licenseEntity.isActive));
        expect(updated.issueReason, equals(licenseEntity.issueReason));
        expect(updated.createdByUserId, equals(licenseEntity.createdByUserId));
      });

      test('returns same instance when no parameters provided', () {
        final copied = licenseEntity.copyWith();

        expect(copied.licenseID, equals(licenseEntity.licenseID));
        expect(copied.applicationId, equals(licenseEntity.applicationId));
        expect(copied.driverId, equals(licenseEntity.driverId));
        expect(copied.licenseClass, equals(licenseEntity.licenseClass));
        expect(copied.issueDate, equals(licenseEntity.issueDate));
        expect(copied.expirationDate, equals(licenseEntity.expirationDate));
        expect(copied.notes, equals(licenseEntity.notes));
        expect(copied.paidFees, equals(licenseEntity.paidFees));
        expect(copied.isActive, equals(licenseEntity.isActive));
        expect(copied.issueReason, equals(licenseEntity.issueReason));
        expect(copied.createdByUserId, equals(licenseEntity.createdByUserId));
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test license',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final entity2 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test license',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in licenseID are not equal', () {
        final entity1 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final entity2 = LicenseEntity(
          licenseID: 2,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in issueReason are not equal', () {
        final entity1 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final entity2 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.renew,
          createdByUserId: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in null vs non-null notes are not equal', () {
        final entity1 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final entity2 = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        expect(licenseEntity.props, equals([
          1,
          10,
          5,
          1,
          DateTime(2024, 1, 1),
          DateTime(2034, 1, 1),
          'Test license',
          100.0,
          true,
          IssueReason.firstTime,
          1,
        ]));
      });
    });
  });
}