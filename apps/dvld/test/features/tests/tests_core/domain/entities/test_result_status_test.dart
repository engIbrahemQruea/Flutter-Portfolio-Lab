import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestResult', () {
    group('Enum Values', () {
      test('fail has correct value and labels', () {
        expect(TestResult.fail.value, equals(0));
        expect(TestResult.fail.labelAr, equals('راسب'));
        expect(TestResult.fail.labelEn, equals('Fail'));
      });

      test('pass has correct value and labels', () {
        expect(TestResult.pass.value, equals(1));
        expect(TestResult.pass.labelAr, equals('ناجح'));
        expect(TestResult.pass.labelEn, equals('Pass'));
      });
    });

    group('fromValue factory', () {
      test('returns pass for value 1', () {
        final result = TestResult.fromValue(1);
        expect(result, equals(TestResult.pass));
      });

      test('returns fail for value 0', () {
        final result = TestResult.fromValue(0);
        expect(result, equals(TestResult.fail));
      });

      test('throws ArgumentError for invalid value', () {
        expect(() => TestResult.fromValue(2), throwsArgumentError);
        expect(() => TestResult.fromValue(-1), throwsArgumentError);
        expect(() => TestResult.fromValue(100), throwsArgumentError);
      });

      test('throws ArgumentError with descriptive message', () {
        try {
          TestResult.fromValue(99);
        } catch (e) {
          expect(e, isA<ArgumentError>());
          expect(e.toString(), contains('Value of TestResult not correct'));
        }
      });
    });

    group('isPassed getter', () {
      test('returns true for pass', () {
        expect(TestResult.pass.isPassed, isTrue);
      });

      test('returns false for fail', () {
        expect(TestResult.fail.isPassed, isFalse);
      });
    });

    group('Equality', () {
      test('identical enum values are equal', () {
        expect(TestResult.pass, equals(TestResult.pass));
        expect(TestResult.fail, equals(TestResult.fail));
      });

      test('different enum values are not equal', () {
        expect(TestResult.pass, isNot(equals(TestResult.fail)));
      });
    });
  });
}