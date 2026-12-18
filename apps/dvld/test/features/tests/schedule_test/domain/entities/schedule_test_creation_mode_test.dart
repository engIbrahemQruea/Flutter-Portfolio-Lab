import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleTestCreationMode', () {
    test('firstTime has correct value', () {
      expect(ScheduleTestCreationMode.firstTime, equals(ScheduleTestCreationMode.firstTime));
    });

    test('retake has correct value', () {
      expect(ScheduleTestCreationMode.retake, equals(ScheduleTestCreationMode.retake));
    });

    test('firstTime and retake are not equal', () {
      expect(ScheduleTestCreationMode.firstTime, isNot(equals(ScheduleTestCreationMode.retake)));
    });

    test('all values accessible', () {
      final values = ScheduleTestCreationMode.values;
      expect(values.length, equals(2));
      expect(values, containsAll([ScheduleTestCreationMode.firstTime, ScheduleTestCreationMode.retake]));
    });
  });

  group('ScheduleMode', () {
    test('addNew has correct value', () {
      expect(ScheduleMode.addNew, equals(ScheduleMode.addNew));
    });

    test('update has correct value', () {
      expect(ScheduleMode.update, equals(ScheduleMode.update));
    });

    test('addNew and update are not equal', () {
      expect(ScheduleMode.addNew, isNot(equals(ScheduleMode.update)));
    });

    test('all values accessible', () {
      final values = ScheduleMode.values;
      expect(values.length, equals(2));
      expect(values, containsAll([ScheduleMode.addNew, ScheduleMode.update]));
    });
  });
}