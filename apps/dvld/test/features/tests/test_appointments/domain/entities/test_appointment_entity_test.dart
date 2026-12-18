import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestAppointmentEntity', () {
    test('props are correct', () {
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

      expect(entity.props, [
        TestAppointmentId(1),
        DateTime(2024, 1, 1),
        100.0,
        false,
        TestTypeId(1),
        LocalLicenseAppId(1),
        UserId(1),
        RetakeTestApplicationId(2),
      ]);
    });

    test('isRetake is true when retakeTestApplicationID is not null', () {
      final entity = TestAppointmentEntity(
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
        retakeTestApplicationID: RetakeTestApplicationId(2),
      );

      expect(entity.isRetake, true);
    });

    test('isRetake is false when retakeTestApplicationID is null', () {
      final entity = TestAppointmentEntity(
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );

      expect(entity.isRetake, false);
    });

    test('equality works', () {
      final entity1 = TestAppointmentEntity(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );

      final entity2 = TestAppointmentEntity(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );

      expect(entity1, equals(entity2));
    });
  });
}
