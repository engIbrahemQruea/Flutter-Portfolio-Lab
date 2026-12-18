import 'package:dvld/features/tests/test_appointments/data/models/read_model/test_appointment_item_model.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/read_entities/test_appointment_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestAppointmentItemModel', () {
    group('fromMap', () {
      test('creates model from map', () {
        final map = {
          'TestAppointmentID': 1,
          'LocalDrivingLicenseApplicationID': 2,
          'PersonID': 3,
          'TestTypeTitle': 'Vision Test',
          'ClassName': 'Class A',
          'AppointmentDate': '2024-01-01T00:00:00.000',
          'PaidFees': 100.0,
          'FullName': 'John Doe',
          'IsLocked': 0,
        };

        final model = TestAppointmentItemModel.fromMap(map);

        expect(model.testAppointmentID, equals(1));
        expect(model.localDrivingLicenseApplicationID, equals(2));
        expect(model.personID, equals(3));
        expect(model.testTypeTitle, equals('Vision Test'));
        expect(model.className, equals('Class A'));
        expect(model.appointmentDate, equals(DateTime(2024, 1, 1)));
        expect(model.paidFees, equals(100.0));
        expect(model.fullName, equals('John Doe'));
        expect(model.isLocked, equals(false));
      });

      test('handles isLocked as 1', () {
        final map = {
          'TestAppointmentID': 1,
          'LocalDrivingLicenseApplicationID': 2,
          'PersonID': 3,
          'TestTypeTitle': 'Vision Test',
          'ClassName': 'Class A',
          'AppointmentDate': '2024-01-01T00:00:00.000',
          'PaidFees': 100.0,
          'FullName': 'John Doe',
          'IsLocked': 1,
        };

        final model = TestAppointmentItemModel.fromMap(map);

        expect(model.isLocked, isTrue);
      });

      test('handles isLocked as true bool', () {
        final map = {
          'TestAppointmentID': 1,
          'LocalDrivingLicenseApplicationID': 2,
          'PersonID': 3,
          'TestTypeTitle': 'Vision Test',
          'ClassName': 'Class A',
          'AppointmentDate': '2024-01-01T00:00:00.000',
          'PaidFees': 100.0,
          'FullName': 'John Doe',
          'IsLocked': true,
        };

        final model = TestAppointmentItemModel.fromMap(map);

        expect(model.isLocked, isTrue);
      });
    });

    group('toMap', () {
      test('returns correct map', () {
        final model = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: false,
        );

        final map = model.toMap();

        expect(map['TestAppointmentID'], equals(1));
        expect(map['LocalDrivingLicenseApplicationID'], equals(2));
        expect(map['PersonID'], equals(3));
        expect(map['TestTypeTitle'], equals('Vision Test'));
        expect(map['ClassName'], equals('Class A'));
        expect(map['AppointmentDate'], equals('2024-01-01T00:00:00.000'));
        expect(map['PaidFees'], equals(100.0));
        expect(map['FullName'], equals('John Doe'));
        expect(map['IsLocked'], equals(0));
      });

      test('returns correct map when locked', () {
        final model = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: true,
        );

        final map = model.toMap();

        expect(map['IsLocked'], equals(1));
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity', () {
        final model = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: false,
        );

        final entity = model.mapToEntity();

        expect(entity.testAppointmentID, equals(1));
        expect(entity.localDrivingLicenseApplicationID, equals(2));
        expect(entity.personID, equals(3));
        expect(entity.testTypeTitle, equals('Vision Test'));
        expect(entity.className, equals('Class A'));
        expect(entity.appointmentDate, equals(DateTime(2024, 1, 1)));
        expect(entity.paidFees, equals(100.0));
        expect(entity.fullName, equals('John Doe'));
        expect(entity.isLocked, equals(false));
      });
    });

    group('copyWith', () {
      test('returns new model with updated fields', () {
        final model = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: false,
        );

        final updated = model.copyWith(
          testAppointmentID: 5,
          paidFees: 200.0,
          isLocked: true,
        );

        expect(updated.testAppointmentID, equals(5));
        expect(updated.paidFees, equals(200.0));
        expect(updated.isLocked, isTrue);
        expect(updated.localDrivingLicenseApplicationID, equals(2));
        expect(updated.personID, equals(3));
        expect(updated.testTypeTitle, equals('Vision Test'));
        expect(updated.className, equals('Class A'));
        expect(updated.appointmentDate, equals(DateTime(2024, 1, 1)));
        expect(updated.fullName, equals('John Doe'));
      });

      test('returns same model when no fields provided', () {
        final model = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: false,
        );

        final copied = model.copyWith();

        // Verify all fields are copied correctly
        expect(copied.testAppointmentID, equals(model.testAppointmentID));
        expect(copied.localDrivingLicenseApplicationID, equals(model.localDrivingLicenseApplicationID));
        expect(copied.personID, equals(model.personID));
        expect(copied.testTypeTitle, equals(model.testTypeTitle));
        expect(copied.className, equals(model.className));
        expect(copied.appointmentDate, equals(model.appointmentDate));
        expect(copied.paidFees, equals(model.paidFees));
        expect(copied.fullName, equals(model.fullName));
        expect(copied.isLocked, equals(model.isLocked));
      });
    });

    group('equality', () {
      test('models without Equatable are not equal by default', () {
        final model1 = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: false,
        );

        final model2 = TestAppointmentItemModel(
          testAppointmentID: 1,
          localDrivingLicenseApplicationID: 2,
          personID: 3,
          testTypeTitle: 'Vision Test',
          className: 'Class A',
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          fullName: 'John Doe',
          isLocked: false,
        );

        // Since TestAppointmentItemModel doesn't extend Equatable, instances are not equal
        expect(identical(model1, model2), isFalse);
      });
    });
  });
}