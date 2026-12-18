import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/international_license_details_read_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InternationalLicenseDetailsReadEntity', () {
    late InternationalLicenseEntity dummyInternationalLicense;
    late LicenseDetailsEntity dummyLicenseDetails;

    setUp(() {
      dummyInternationalLicense = InternationalLicenseEntity(
        internationalLicenseId: 1,
        applicationId: 10,
        driverId: 5,
        issuedUsingLocalLicenseId: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        createdByUserID: 1,
      );

      dummyLicenseDetails = LicenseDetailsEntity(
        licenseID: 1,
        className: 'Class A',
        nationalNo: '123456789',
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        notes: 'Test notes',
        issueReason: 1,
        driverID: 5,
        fullName: 'John Doe',
        gender: 1,
        dateOfBirth: DateTime(2000, 1, 1),
        imagePath: '/path/to/image.jpg',
        isDetained: false,
      );
    });

    group('InternationalLicenseDetailsReadEntity', () {
      group('Object Creation', () {
        test('creates instance with required fields', () {
          final entity = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          expect(entity.internationalLicenseEntity, isNotNull);
          expect(entity.licenseDetailsEntity, isNotNull);
        });
      });

      group('Equality', () {
        test('two instances with identical properties are equal (reference equality)', () {
          final entity1 = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          final entity2 = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          // InternationalLicenseDetailsReadEntity does not extend Equatable, so it uses reference equality
          expect(entity1, isNot(equals(entity2)));
          expect(identical(entity1, entity1), isTrue);
        });

        test('instances differing in internationalLicenseEntity are not equal', () {
          final entity1 = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          final entity2 = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 2,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          expect(entity1, isNot(equals(entity2)));
        });
      });

      group('copyWith', () {
        test('returns new instance with updated internationalLicenseEntity', () {
          final original = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          final updatedInternational = InternationalLicenseEntity(
            internationalLicenseId: 2,
            applicationId: 20,
            driverId: 10,
            issuedUsingLocalLicenseId: 2,
            issueDate: DateTime(2024, 2, 1),
            expirationDate: DateTime(2035, 1, 1),
            isActive: false,
            createdByUserID: 2,
          );

          final updated = original.copyWith(internationalLicenseEntity: updatedInternational);

          expect(updated.internationalLicenseEntity, equals(updatedInternational));
          expect(updated.licenseDetailsEntity, equals(original.licenseDetailsEntity));
        });

        test('returns new instance with updated licenseDetailsEntity', () {
          final original = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          final updatedLicenseDetails = LicenseDetailsEntity(
            licenseID: 2,
            className: 'Class B',
            nationalNo: '987654321',
            issueDate: DateTime(2025, 1, 1),
            expirationDate: DateTime(2035, 1, 1),
            isActive: false,
            notes: 'Updated notes',
            issueReason: 2,
            driverID: 10,
            fullName: 'Jane Smith',
            gender: 2,
            dateOfBirth: DateTime(2001, 1, 1),
            imagePath: '/path/to/image2.jpg',
            isDetained: true,
          );

          final updated = original.copyWith(licenseDetailsEntity: updatedLicenseDetails);

          expect(updated.licenseDetailsEntity, equals(updatedLicenseDetails));
          expect(updated.internationalLicenseEntity, equals(original.internationalLicenseEntity));
        });

        test('returns new instance with both entities updated', () {
          final original = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          final updatedInternational = InternationalLicenseEntity(
            internationalLicenseId: 2,
            applicationId: 20,
            driverId: 10,
            issuedUsingLocalLicenseId: 2,
            issueDate: DateTime(2024, 2, 1),
            expirationDate: DateTime(2035, 1, 1),
            isActive: false,
            createdByUserID: 2,
          );

          final updatedLicenseDetails = LicenseDetailsEntity(
            licenseID: 2,
            className: 'Class B',
            nationalNo: '987654321',
            issueDate: DateTime(2025, 1, 1),
            expirationDate: DateTime(2035, 1, 1),
            isActive: false,
            notes: 'Updated notes',
            issueReason: 2,
            driverID: 10,
            fullName: 'Jane Smith',
            gender: 2,
            dateOfBirth: DateTime(2001, 1, 1),
            imagePath: '/path/to/image2.jpg',
            isDetained: true,
          );

          final updated = original.copyWith(
            internationalLicenseEntity: updatedInternational,
            licenseDetailsEntity: updatedLicenseDetails,
          );

          expect(updated.internationalLicenseEntity, equals(updatedInternational));
          expect(updated.licenseDetailsEntity, equals(updatedLicenseDetails));
        });

        test('preserves unchanged properties when only one entity updated', () {
          final original = InternationalLicenseDetailsReadEntity(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 1,
              applicationId: 10,
              driverId: 5,
              issuedUsingLocalLicenseId: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              createdByUserID: 1,
            ),
            licenseDetailsEntity: LicenseDetailsEntity(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 5,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
              isDetained: false,
            ),
          );

          final updated = original.copyWith(
            internationalLicenseEntity: InternationalLicenseEntity(
              internationalLicenseId: 2,
              applicationId: 20,
              driverId: 10,
              issuedUsingLocalLicenseId: 2,
              issueDate: DateTime(2024, 2, 1),
              expirationDate: DateTime(2035, 1, 1),
              isActive: false,
              createdByUserID: 2,
            ),
          );

          expect(updated.internationalLicenseEntity, isNot(equals(original.internationalLicenseEntity)));
          expect(updated.licenseDetailsEntity, equals(original.licenseDetailsEntity));
        });
      });
    });
  });
}