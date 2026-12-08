import 'package:dvld/features/tests/test_appointments/domain/entities/read_entities/test_appointment_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestAppointmentItemEntity', () {
    test('props are correct', () {
      final entity = TestAppointmentItemEntity(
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

      expect(entity.props, [
        1,
        2,
        3,
        'Vision Test',
        'Class A',
        DateTime(2024, 1, 1),
        100.0,
        'John Doe',
        false,
      ]);
    });

    test('equality works', () {
      final entity1 = TestAppointmentItemEntity(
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

      final entity2 = TestAppointmentItemEntity(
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

      expect(entity1, equals(entity2));
    });

    test('inequality works', () {
      final entity1 = TestAppointmentItemEntity(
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

      final entity2 = TestAppointmentItemEntity(
        testAppointmentID: 2,
        localDrivingLicenseApplicationID: 2,
        personID: 3,
        testTypeTitle: 'Vision Test',
        className: 'Class A',
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100.0,
        fullName: 'John Doe',
        isLocked: false,
      );

      expect(entity1, isNot(equals(entity2)));
    });
  });
}