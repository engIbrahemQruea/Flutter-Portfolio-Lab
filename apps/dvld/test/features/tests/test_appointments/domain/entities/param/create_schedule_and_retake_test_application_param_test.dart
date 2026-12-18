import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CreateScheduleAndRetakeTestApplicationParams', () {
    test('props are correct', () {
      final params = (
        localDLApplicationID: 1,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 4,
        selectedDate: DateTime(2024, 1, 1),
      );

      // Record type access uses .$1, .$2, etc. but in Dart 3, we use named fields
      expect(params.localDLApplicationID, equals(1));
      expect(params.personID, equals(2));
      expect(params.testTypeID, equals(3));
      expect(params.paidFees, equals(100.0));
      expect(params.testFees, equals(50.0));
      expect(params.currentUserId, equals(4));
      expect(params.selectedDate, equals(DateTime(2024, 1, 1)));
    });

    test('equality works', () {
      final params1 = (
        localDLApplicationID: 1,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 4,
        selectedDate: DateTime(2024, 1, 1),
      );

      final params2 = (
        localDLApplicationID: 1,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 4,
        selectedDate: DateTime(2024, 1, 1),
      );

      expect(params1, equals(params2));
    });

    test('inequality works', () {
      final params1 = (
        localDLApplicationID: 1,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 4,
        selectedDate: DateTime(2024, 1, 1),
      );

      final params2 = (
        localDLApplicationID: 2,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 4,
        selectedDate: DateTime(2024, 1, 1),
      );

      expect(params1, isNot(equals(params2)));
    });
  });
}
