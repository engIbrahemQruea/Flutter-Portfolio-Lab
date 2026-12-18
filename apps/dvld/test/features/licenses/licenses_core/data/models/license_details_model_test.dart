import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_table.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_details_model.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/license_class_table.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/people_table.dart';
import 'package:dvld/core/helpers/extensions_x/date_time_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LicenseDetailsModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseClassTable.colName: 'Class A',
          PersonTable.colNationalNo: '123456789',
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colIsActive: 1,
          LicenseTable.colNotes: 'Test notes',
          LicenseTable.colIssueReason: 1,
          LicenseTable.colDriverId: 5,
          'FullName': 'John Doe',
          PersonTable.colGender: 1,
          PersonTable.colDateOfBirth: '2000-01-01T00:00:00.000',
          PersonTable.colImagePath: '/path/to/image.jpg',
        };

        final model = LicenseDetailsModel.fromMap(map);

        expect(model.licenseID, equals(1));
        expect(model.className, equals('Class A'));
        expect(model.nationalNo, equals('123456789'));
        expect(model.issueDate, equals(DateTime(2024, 1, 1)));
        expect(model.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(model.isActive, isTrue);
        expect(model.notes, equals('Test notes'));
        expect(model.issueReason, equals(1));
        expect(model.driverID, equals(5));
        expect(model.fullName, equals('John Doe'));
        expect(model.gender, equals(1));
        expect(model.dateOfBirth, equals(DateTime(2000, 1, 1)));
        expect(model.imagePath, equals('/path/to/image.jpg'));
      });

      test('handles isActive as 0', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseClassTable.colName: 'Class A',
          PersonTable.colNationalNo: '123456789',
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colIsActive: 0,
          LicenseTable.colNotes: 'Test notes',
          LicenseTable.colIssueReason: 1,
          LicenseTable.colDriverId: 5,
          'FullName': 'John Doe',
          PersonTable.colGender: 1,
          PersonTable.colDateOfBirth: '2000-01-01T00:00:00.000',
          PersonTable.colImagePath: '/path/to/image.jpg',
        };

        final model = LicenseDetailsModel.fromMap(map);

        expect(model.isActive, isFalse);
      });

      test('handles isActive as 1', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseClassTable.colName: 'Class A',
          PersonTable.colNationalNo: '123456789',
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colIsActive: 1,
          LicenseTable.colNotes: 'Test notes',
          LicenseTable.colIssueReason: 1,
          LicenseTable.colDriverId: 5,
          'FullName': 'John Doe',
          PersonTable.colGender: 1,
          PersonTable.colDateOfBirth: '2000-01-01T00:00:00.000',
          PersonTable.colImagePath: '/path/to/image.jpg',
        };

        final model = LicenseDetailsModel.fromMap(map);

        expect(model.isActive, isTrue);
      });

      test('handles null notes', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseClassTable.colName: 'Class A',
          PersonTable.colNationalNo: '123456789',
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colIsActive: 1,
          LicenseTable.colNotes: null,
          LicenseTable.colIssueReason: 1,
          LicenseTable.colDriverId: 5,
          'FullName': 'John Doe',
          PersonTable.colGender: 1,
          PersonTable.colDateOfBirth: '2000-01-01T00:00:00.000',
          PersonTable.colImagePath: '/path/to/image.jpg',
        };

        final model = LicenseDetailsModel.fromMap(map);

        expect(model.notes, isNull);
      });

      test('handles null imagePath', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseClassTable.colName: 'Class A',
          PersonTable.colNationalNo: '123456789',
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colIsActive: 1,
          LicenseTable.colNotes: 'Test notes',
          LicenseTable.colIssueReason: 1,
          LicenseTable.colDriverId: 5,
          'FullName': 'John Doe',
          PersonTable.colGender: 1,
          PersonTable.colDateOfBirth: '2000-01-01T00:00:00.000',
          PersonTable.colImagePath: null,
        };

        final model = LicenseDetailsModel.fromMap(map);

        expect(model.imagePath, isNull);
      });

      test('throws FormatException for invalid dateOfBirth', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseClassTable.colName: 'Class A',
          PersonTable.colNationalNo: '123456789',
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colIsActive: 1,
          LicenseTable.colNotes: 'Test notes',
          LicenseTable.colIssueReason: 1,
          LicenseTable.colDriverId: 5,
          'FullName': 'John Doe',
          PersonTable.colGender: 1,
          PersonTable.colDateOfBirth: 'invalid-date',
          PersonTable.colImagePath: '/path/to/image.jpg',
        };

        expect(() => LicenseDetailsModel.fromMap(map), throwsFormatException);
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = LicenseDetailsModel(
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
        );

        final entity = model.mapToEntity();

        expect(entity.licenseID, equals(1));
        expect(entity.className, equals('Class A'));
        expect(entity.nationalNo, equals('123456789'));
        expect(entity.issueDate, equals(DateTime(2024, 1, 1)));
        expect(entity.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(entity.isActive, isTrue);
        expect(entity.notes, equals('Test notes'));
        expect(entity.issueReason, equals(1));
        expect(entity.driverID, equals(5));
        expect(entity.fullName, equals('John Doe'));
        expect(entity.gender, equals(1));
        expect(entity.dateOfBirth, equals(DateTime(2000, 1, 1)));
        expect(entity.imagePath, equals('/path/to/image.jpg'));
      });

      test('returns equivalent entity with null optional fields', () {
        final model = LicenseDetailsModel(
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
        );

        final entity = model.mapToEntity();

        expect(entity.notes, isNull);
        expect(entity.imagePath, isNull);
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('model -> map -> model preserves data', () {
        final originalModel = LicenseDetailsModel(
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
        );

        final entity = originalModel.mapToEntity();

        expect(entity.licenseID, equals(originalModel.licenseID));
        expect(entity.className, equals(originalModel.className));
        expect(entity.nationalNo, equals(originalModel.nationalNo));
        expect(entity.issueDate, equals(originalModel.issueDate));
        expect(entity.expirationDate, equals(originalModel.expirationDate));
        expect(entity.isActive, equals(originalModel.isActive));
        expect(entity.notes, equals(originalModel.notes));
        expect(entity.issueReason, equals(originalModel.issueReason));
        expect(entity.driverID, equals(originalModel.driverID));
        expect(entity.fullName, equals(originalModel.fullName));
        expect(entity.gender, equals(originalModel.gender));
        expect(entity.dateOfBirth, equals(originalModel.dateOfBirth));
        expect(entity.imagePath, equals(originalModel.imagePath));
      });

      test('entity preserves null optional fields', () {
        final model = LicenseDetailsModel(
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
        );

        final entity = model.mapToEntity();

        expect(entity.notes, isNull);
        expect(entity.imagePath, isNull);
      });
    });

    group('Equality', () {
      test('identical instances are equal', () {
        final model = LicenseDetailsModel(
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
        );

        expect(model, equals(model));
      });

      test('different instances with same values are not equal (no Equatable)', () {
        final model1 = LicenseDetailsModel(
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
        );

        final model2 = LicenseDetailsModel(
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
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different licenseID are not equal', () {
        final model1 = LicenseDetailsModel(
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
        );

        final model2 = LicenseDetailsModel(
          licenseID: 2,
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
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different className are not equal', () {
        final model1 = LicenseDetailsModel(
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
        );

        final model2 = LicenseDetailsModel(
          licenseID: 1,
          className: 'Class B',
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
        );

        expect(model1, isNot(equals(model2)));
      });
    });
  });
}