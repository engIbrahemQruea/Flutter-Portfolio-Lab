import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleTestType', () {
    group('Enum Values', () {
      test('vision has correct value', () {
        expect(ScheduleTestType.vision.value, equals(1));
      });

      test('written has correct value', () {
        expect(ScheduleTestType.written.value, equals(2));
      });

      test('street has correct value', () {
        expect(ScheduleTestType.street.value, equals(3));
      });
    });

    group('Equality', () {
      test('identical values are equal', () {
        expect(ScheduleTestType.vision, equals(ScheduleTestType.vision));
        expect(ScheduleTestType.written, equals(ScheduleTestType.written));
        expect(ScheduleTestType.street, equals(ScheduleTestType.street));
      });

      test('different values are not equal', () {
        expect(ScheduleTestType.vision, isNot(equals(ScheduleTestType.written)));
        expect(ScheduleTestType.written, isNot(equals(ScheduleTestType.street)));
        expect(ScheduleTestType.street, isNot(equals(ScheduleTestType.vision)));
      });
    });

    group('All Values', () {
      test('all values accessible', () {
        final values = ScheduleTestType.values;
        expect(values.length, equals(3));
        expect(values, containsAll([ScheduleTestType.vision, ScheduleTestType.written, ScheduleTestType.street]));
      });
    });

    group('Name Property', () {
      test('vision has correct name', () {
        expect(ScheduleTestType.vision.name, equals('vision'));
      });

      test('written has correct name', () {
        expect(ScheduleTestType.written.name, equals('written'));
      });

      test('street has correct name', () {
        expect(ScheduleTestType.street.name, equals('street'));
      });
    });
  });
}