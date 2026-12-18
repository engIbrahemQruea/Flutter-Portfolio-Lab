import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/tests/test_appointments/data/models/test_appointment_model.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestAppointmentModel', () {
    group('fromEntity', () {
      test('creates model with all fields', () {
        final entity = TestAppointmentEntity(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
          retakeTestApplicationID: RetakeTestApplicationId(2),
        );

        final model = TestAppointmentModel.fromEntity(entity);

        expect(model.testAppointmentID, equals(TestAppointmentId(1)));
        expect(model.appointmentDate, equals(DateTime(2024, 1, 1)));
        expect(model.paidFees, equals(100.0));
        expect(model.isLocked, equals(false));
        expect(model.testTypeID, equals(TestTypeId(1)));
        expect(model.localDrLiApplicationID, equals(LocalLicenseAppId(1)));
        expect(model.createdByUserID, equals(UserId(1)));
        expect(model.retakeTestApplicationID, equals(RetakeTestApplicationId(2)));
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity', () {
        final model = TestAppointmentModel(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
          retakeTestApplicationID: RetakeTestApplicationId(2),
        );

        final entity = model.mapToEntity();

        expect(entity.testAppointmentID, equals(TestAppointmentId(1)));
        expect(entity.appointmentDate, equals(DateTime(2024, 1, 1)));
        expect(entity.paidFees, equals(100.0));
        expect(entity.isLocked, equals(false));
        expect(entity.testTypeID, equals(TestTypeId(1)));
        expect(entity.localDrLiApplicationID, equals(LocalLicenseAppId(1)));
        expect(entity.createdByUserID, equals(UserId(1)));
        expect(entity.retakeTestApplicationID, equals(RetakeTestApplicationId(2)));
      });
    });

    group('toMap', () {
      test('returns correct map with all fields', () {
        final model = TestAppointmentModel(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
          retakeTestApplicationID: RetakeTestApplicationId(2),
        );

        final map = model.toMap();

        expect(map['TestAppointmentID'], equals(1));
        expect(map['AppointmentDate'], equals('2024-01-01T00:00:00.000'));
        expect(map['PaidFees'], equals(100.0));
        expect(map['IsLocked'], equals(0));
        expect(map['TestTypeID'], equals(1));
        expect(map['LocalDrivingLicenseApplicationID'], equals(1));
        expect(map['CreatedByUserID'], equals(1));
        expect(map['RetakeTestApplicationID'], equals(2));
      });

      test('returns map with null RetakeTestApplicationID field', () {
        final model = TestAppointmentModel(
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final map = model.toMap();

        expect(map.containsKey('TestAppointmentID'), isFalse);
        expect(map.containsKey('RetakeTestApplicationID'), isTrue);
        expect(map['RetakeTestApplicationID'], isNull);
      });
    });

    group('fromMap', () {
      test('creates model from map', () {
        final map = {
          'TestAppointmentID': 1,
          'AppointmentDate': '2024-01-01T00:00:00.000',
          'PaidFees': 100.0,
          'IsLocked': 0,
          'TestTypeID': 1,
          'LocalDrivingLicenseApplicationID': 1,
          'CreatedByUserID': 1,
          'RetakeTestApplicationID': 2,
        };

        final model = TestAppointmentModel.fromMap(map);

        expect(model.testAppointmentID, equals(TestAppointmentId(1)));
        expect(model.appointmentDate, equals(DateTime(2024, 1, 1)));
        expect(model.paidFees, equals(100.0));
        expect(model.isLocked, equals(false));
        expect(model.testTypeID, equals(TestTypeId(1)));
        expect(model.localDrLiApplicationID, equals(LocalLicenseAppId(1)));
        expect(model.createdByUserID, equals(UserId(1)));
        expect(model.retakeTestApplicationID, equals(RetakeTestApplicationId(2)));
      });

      test('handles null retakeTestApplicationID', () {
        final map = {
          'TestAppointmentID': 1,
          'AppointmentDate': '2024-01-01T00:00:00.000',
          'PaidFees': 100.0,
          'IsLocked': 0,
          'TestTypeID': 1,
          'LocalDrivingLicenseApplicationID': 1,
          'CreatedByUserID': 1,
        };

        final model = TestAppointmentModel.fromMap(map);

        expect(model.retakeTestApplicationID, isNull);
      });

      test('handles isLocked as 1', () {
        final map = {
          'TestAppointmentID': 1,
          'AppointmentDate': '2024-01-01T00:00:00.000',
          'PaidFees': 100.0,
          'IsLocked': 1,
          'TestTypeID': 1,
          'LocalDrivingLicenseApplicationID': 1,
          'CreatedByUserID': 1,
        };

        final model = TestAppointmentModel.fromMap(map);

        expect(model.isLocked, isTrue);
      });
    });

    group('equality', () {
      test('models without Equatable are not equal by default', () {
        final model1 = TestAppointmentModel(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        final model2 = TestAppointmentModel(
          testAppointmentID: TestAppointmentId(1),
          appointmentDate: DateTime(2024, 1, 1),
          paidFees: 100.0,
          isLocked: false,
          testTypeID: TestTypeId(1),
          localDrLiApplicationID: LocalLicenseAppId(1),
          createdByUserID: UserId(1),
        );

        // Since TestAppointmentModel doesn't extend Equatable, instances are not equal
        expect(identical(model1, model2), isFalse);
      });
    });
  });
}