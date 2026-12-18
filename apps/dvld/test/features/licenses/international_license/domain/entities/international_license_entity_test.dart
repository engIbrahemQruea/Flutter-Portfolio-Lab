import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InternationalLicenseEntity', () {
    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity.internationalLicenseId, equals(1));
        expect(entity.applicationId, equals(10));
        expect(entity.driverId, equals(5));
        expect(entity.issuedUsingLocalLicenseId, equals(1));
        expect(entity.issueDate, equals(DateTime(2024, 1, 1)));
        expect(entity.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(entity.isActive, isTrue);
        expect(entity.createdByUserID, equals(1));
      });

      test('creates instance with null internationalLicenseId', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: null,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity.internationalLicenseId, isNull);
      });

      test('creates instance with isActive false', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: false,
          createdByUserID: 1,
        );

        expect(entity.isActive, isFalse);
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity2 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in internationalLicenseId are not equal', () {
        final entity1 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity2 = InternationalLicenseEntity(
          internationalLicenseId: 2,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in applicationId are not equal', () {
        final entity1 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity2 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 20,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in driverId are not equal', () {
        final entity1 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity2 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 6,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in isActive are not equal', () {
        final entity1 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity2 = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: false,
          createdByUserID: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity.props, equals([
          1,
          10,
          5,
          1,
          DateTime(2024, 1, 1),
          DateTime(2034, 1, 1),
          true,
          1,
        ]));
      });

      test('props contains null for internationalLicenseId when null', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: null,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(entity.props, containsAll([null, 10, 5, 1, DateTime(2024, 1, 1), DateTime(2034, 1, 1), true, 1]));
      });
    });

  group('isExpiredDate getter', () {
    test('returns true when expirationDate is in the past', () {
      final entity = InternationalLicenseEntity(
        internationalLicenseId: 1,
        applicationId: 10,
        driverId: 5,
        issuedUsingLocalLicenseId: 1,
        issueDate: DateTime(2020, 1, 1),
        expirationDate: DateTime(2023, 1, 1),
        isActive: true,
        createdByUserID: 1,
      );

      expect(entity.isExpiredDate, isTrue);
    });

    test('returns false when expirationDate is in the future', () {
      final entity = InternationalLicenseEntity(
        internationalLicenseId: 1,
        applicationId: 10,
        driverId: 5,
        issuedUsingLocalLicenseId: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        createdByUserID: 1,
      );

      expect(entity.isExpiredDate, isFalse);
    });

    test('returns true when expirationDate is in the past (a few seconds ago)', () {
      final entity = InternationalLicenseEntity(
        internationalLicenseId: 1,
        applicationId: 10,
        driverId: 5,
        issuedUsingLocalLicenseId: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime.now().subtract(const Duration(seconds: 1)),
        isActive: true,
        createdByUserID: 1,
      );

      expect(entity.isExpiredDate, isTrue);
    });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // InternationalLicenseEntity does not have a copyWith method
        expect(true, isTrue);
      });
    });
  });
}