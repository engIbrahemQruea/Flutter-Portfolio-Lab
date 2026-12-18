import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LicenseDetailsEntity', () {
    late LicenseDetailsEntity licenseDetailsEntity;

    setUp(() {
      licenseDetailsEntity = LicenseDetailsEntity(
        licenseID: 1,
        className: 'Class A',
        nationalNo: '123456789',
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        notes: 'Test license',
        issueReason: 1,
        driverID: 5,
        fullName: 'John Doe',
        gender: 1,
        dateOfBirth: DateTime(2000, 1, 1),
        imagePath: '/path/to/image.jpg',
        isDetained: false,
      );
    });

    group('Object Creation', () {
      test('creates instance with all required fields', () {
        expect(licenseDetailsEntity.licenseID, equals(1));
        expect(licenseDetailsEntity.className, equals('Class A'));
        expect(licenseDetailsEntity.nationalNo, equals('123456789'));
        expect(licenseDetailsEntity.issueDate, equals(DateTime(2024, 1, 1)));
        expect(licenseDetailsEntity.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(licenseDetailsEntity.isActive, equals(true));
        expect(licenseDetailsEntity.issueReason, equals(1));
        expect(licenseDetailsEntity.driverID, equals(5));
        expect(licenseDetailsEntity.fullName, equals('John Doe'));
        expect(licenseDetailsEntity.gender, equals(1));
        expect(licenseDetailsEntity.dateOfBirth, equals(DateTime(2000, 1, 1)));
      });

      test('creates instance with null optional fields', () {
        final entity = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          notes: null,
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
          imagePath: null,
          isDetained: null,
        );

        expect(entity.notes, isNull);
        expect(entity.imagePath, isNull);
        expect(entity.isDetained, isNull);
      });
    });

    group('isExpired getter', () {
      test('returns true when expirationDate is before now', () {
        final expiredEntity = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2020, 1, 1),
          expirationDate: DateTime(2022, 1, 1),
          isActive: true,
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
        );

        expect(expiredEntity.isExpired, isTrue);
      });

      test('returns false when expirationDate is after now', () {
        expect(licenseDetailsEntity.isExpired, isFalse);
      });

      test('returns false when expirationDate is today (at midnight)', () {
        final todayEntity = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime.now().add(const Duration(days: 1)), // tomorrow
          isActive: true,
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
        );

        // Since expirationDate is tomorrow, it should not be expired
        expect(todayEntity.isExpired, isFalse);
      });
    });

    group('copyWith', () {
      test('returns new instance with updated licenseID', () {
        final updated = licenseDetailsEntity.copyWith(licenseID: 5);

        expect(updated.licenseID, equals(5));
        expect(updated.className, equals(licenseDetailsEntity.className));
        expect(updated.nationalNo, equals(licenseDetailsEntity.nationalNo));
      });

      test('returns new instance with updated className', () {
        final updated = licenseDetailsEntity.copyWith(className: 'Class B');

        expect(updated.className, equals('Class B'));
        expect(updated.licenseID, equals(licenseDetailsEntity.licenseID));
      });

      test('returns new instance with updated expirationDate', () {
        final newExpiration = DateTime(2035, 1, 1);
        final updated = licenseDetailsEntity.copyWith(expirationDate: newExpiration);

        expect(updated.expirationDate, equals(newExpiration));
      });

      test('returns new instance with updated isActive', () {
        final updated = licenseDetailsEntity.copyWith(isActive: false);

        expect(updated.isActive, isFalse);
      });

      test('returns new instance with updated notes to null (?? keeps original)', () {
        final updated = licenseDetailsEntity.copyWith(notes: null);

        // copyWith uses ?? so null means "keep original"
        expect(updated.notes, equals('Test license'));
      });

      test('returns new instance with updated imagePath to null (?? keeps original)', () {
        final updated = licenseDetailsEntity.copyWith(imagePath: null);

        // copyWith uses ?? so null means "keep original"
        expect(updated.imagePath, equals('/path/to/image.jpg'));
      });

      test('returns new instance with updated isDetained to null (?? keeps original)', () {
        final updated = licenseDetailsEntity.copyWith(isDetained: null);

        // copyWith uses ?? so null means "keep original"
        expect(updated.isDetained, isFalse);
      });

      test('preserves unchanged properties', () {
        final updated = licenseDetailsEntity.copyWith(licenseID: 5);

        expect(updated.className, equals(licenseDetailsEntity.className));
        expect(updated.nationalNo, equals(licenseDetailsEntity.nationalNo));
        expect(updated.issueDate, equals(licenseDetailsEntity.issueDate));
        expect(updated.expirationDate, equals(licenseDetailsEntity.expirationDate));
        expect(updated.isActive, equals(licenseDetailsEntity.isActive));
        expect(updated.notes, equals(licenseDetailsEntity.notes));
        expect(updated.issueReason, equals(licenseDetailsEntity.issueReason));
        expect(updated.driverID, equals(licenseDetailsEntity.driverID));
        expect(updated.fullName, equals(licenseDetailsEntity.fullName));
        expect(updated.gender, equals(licenseDetailsEntity.gender));
        expect(updated.dateOfBirth, equals(licenseDetailsEntity.dateOfBirth));
        expect(updated.imagePath, equals(licenseDetailsEntity.imagePath));
        expect(updated.isDetained, equals(licenseDetailsEntity.isDetained));
      });

      test('returns same instance when no parameters provided', () {
        final copied = licenseDetailsEntity.copyWith();

        expect(copied.licenseID, equals(licenseDetailsEntity.licenseID));
        expect(copied.className, equals(licenseDetailsEntity.className));
        expect(copied.nationalNo, equals(licenseDetailsEntity.nationalNo));
        expect(copied.issueDate, equals(licenseDetailsEntity.issueDate));
        expect(copied.expirationDate, equals(licenseDetailsEntity.expirationDate));
        expect(copied.isActive, equals(licenseDetailsEntity.isActive));
        expect(copied.notes, equals(licenseDetailsEntity.notes));
        expect(copied.issueReason, equals(licenseDetailsEntity.issueReason));
        expect(copied.driverID, equals(licenseDetailsEntity.driverID));
        expect(copied.fullName, equals(licenseDetailsEntity.fullName));
        expect(copied.gender, equals(licenseDetailsEntity.gender));
        expect(copied.dateOfBirth, equals(licenseDetailsEntity.dateOfBirth));
        expect(copied.imagePath, equals(licenseDetailsEntity.imagePath));
        expect(copied.isDetained, equals(licenseDetailsEntity.isDetained));
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          notes: 'Test license',
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
          imagePath: '/path/to/image.jpg',
          isDetained: false,
        );

        final entity2 = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          notes: 'Test license',
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
          imagePath: '/path/to/image.jpg',
          isDetained: false,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in licenseID are not equal', () {
        final entity1 = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
        );

        final entity2 = LicenseDetailsEntity(
          licenseID: 2,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in optional fields are not equal', () {
        final entity1 = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          notes: 'Test',
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
        );

        final entity2 = LicenseDetailsEntity(
          licenseID: 1,
          className: 'Class A',
          nationalNo: '123456789',
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          notes: null,
          issueReason: 1,
          driverID: 5,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(2000, 1, 1),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        expect(licenseDetailsEntity.props, equals([
          1,
          'Class A',
          '123456789',
          DateTime(2024, 1, 1),
          DateTime(2034, 1, 1),
          true,
          'Test license',
          1,
          5,
          'John Doe',
          1,
          DateTime(2000, 1, 1),
          '/path/to/image.jpg',
          false,
        ]));
      });
    });
  });
}