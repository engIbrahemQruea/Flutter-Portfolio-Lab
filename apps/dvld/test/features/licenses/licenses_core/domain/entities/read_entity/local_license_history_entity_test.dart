import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/read_entity/local_license_history_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalLicenseHistoryEntity', () {
    late LicenseEntity licenseEntity;
    late LocalLicenseHistoryEntity historyEntity;

    setUp(() {
      licenseEntity = LicenseEntity(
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

      historyEntity = LocalLicenseHistoryEntity(
        licenseEntity: licenseEntity,
        className: 'Class A',
      );
    });

    group('Object Creation', () {
      test('creates instance with required fields', () {
        expect(historyEntity.licenseEntity, equals(licenseEntity));
        expect(historyEntity.className, equals('Class A'));
      });
    });

    group('isExpired getter', () {
      test('returns true when licenseEntity is expired', () {
        final expiredLicense = LicenseEntity(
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

        final expiredHistory = LocalLicenseHistoryEntity(
          licenseEntity: expiredLicense,
          className: 'Class A',
        );

        expect(expiredHistory.isExpired, isTrue);
      });

      test('returns false when licenseEntity is not expired', () {
        expect(historyEntity.isExpired, isFalse);
      });
    });

    group('copyWith', () {
      test('returns new instance with updated className', () {
        final updated = historyEntity.copyWith(className: 'Class B');

        expect(updated.className, equals('Class B'));
        expect(updated.licenseEntity, equals(historyEntity.licenseEntity));
      });

      test('returns new instance with updated licenseEntity', () {
        final newLicense = LicenseEntity(
          licenseID: 2,
          applicationId: 20,
          driverId: 10,
          licenseClass: 2,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 200.0,
          isActive: true,
          issueReason: IssueReason.renew,
          createdByUserId: 2,
        );

        final updated = historyEntity.copyWith(licenseEntity: newLicense);

        expect(updated.licenseEntity, equals(newLicense));
        expect(updated.className, equals('Class A'));
      });

      test('preserves unchanged properties when only className updated', () {
        final updated = historyEntity.copyWith(className: 'Class B');

        expect(updated.className, equals('Class B'));
        expect(updated.licenseEntity, equals(historyEntity.licenseEntity));
      });

      test('preserves unchanged properties when only licenseEntity updated', () {
        final newLicense = LicenseEntity(
          licenseID: 2,
          applicationId: 20,
          driverId: 10,
          licenseClass: 2,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 200.0,
          isActive: true,
          issueReason: IssueReason.renew,
          createdByUserId: 2,
        );

        final updated = historyEntity.copyWith(licenseEntity: newLicense);

        expect(updated.licenseEntity, equals(newLicense));
        expect(updated.className, equals('Class A'));
      });

      test('returns same instance when no parameters provided', () {
        final copied = historyEntity.copyWith();

        expect(copied.licenseEntity, equals(historyEntity.licenseEntity));
        expect(copied.className, equals(historyEntity.className));
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = LocalLicenseHistoryEntity(
          licenseEntity: licenseEntity,
          className: 'Class A',
        );

        final entity2 = LocalLicenseHistoryEntity(
          licenseEntity: licenseEntity,
          className: 'Class A',
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in className are not equal', () {
        final entity1 = LocalLicenseHistoryEntity(
          licenseEntity: licenseEntity,
          className: 'Class A',
        );

        final entity2 = LocalLicenseHistoryEntity(
          licenseEntity: licenseEntity,
          className: 'Class B',
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in licenseEntity are not equal', () {
        final differentLicense = LicenseEntity(
          licenseID: 2,
          applicationId: 20,
          driverId: 10,
          licenseClass: 2,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 200.0,
          isActive: true,
          issueReason: IssueReason.renew,
          createdByUserId: 2,
        );

        final entity1 = LocalLicenseHistoryEntity(
          licenseEntity: licenseEntity,
          className: 'Class A',
        );

        final entity2 = LocalLicenseHistoryEntity(
          licenseEntity: differentLicense,
          className: 'Class A',
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        expect(historyEntity.props, equals([
          licenseEntity,
          'Class A',
        ]));
      });
    });
  });
}