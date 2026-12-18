import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestEntity', () {
    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        expect(entity.testAppointmentId, equals(1));
        expect(entity.testResult, equals(TestResult.pass));
        expect(entity.createdByUserId, equals(1));
      });

      test('creates instance with all optional fields', () {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: 'Test passed successfully',
          createdByUserId: 1,
        );

        expect(entity.testID, equals(1));
        expect(entity.notes, equals('Test passed successfully'));
      });

      test('creates instance with null optional fields', () {
        final entity = TestEntity(
          testID: null,
          testAppointmentId: 1,
          testResult: TestResult.fail,
          notes: null,
          createdByUserId: 1,
        );

        expect(entity.testID, isNull);
        expect(entity.notes, isNull);
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = TestEntity(
          testID: 1,
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 1,
        );

        final entity2 = TestEntity(
          testID: 1,
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 1,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in required property are not equal', () {
        final entity1 = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        final entity2 = TestEntity(
          testAppointmentId: 2,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in optional property are not equal', () {
        final entity1 = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: 'Note 1',
          createdByUserId: 1,
        );

        final entity2 = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: 'Note 2',
          createdByUserId: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testResult are not equal', () {
        final entity1 = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        final entity2 = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.fail,
          createdByUserId: 1,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test notes',
          createdByUserId: 3,
        );

        expect(entity.props, equals([
          1,
          2,
          TestResult.pass,
          'Test notes',
          3,
        ]));
      });

      test('props contains null values for optional fields when null', () {
        final entity = TestEntity(
          testID: null,
          testAppointmentId: 1,
          testResult: TestResult.pass,
          notes: null,
          createdByUserId: 1,
        );

        expect(entity.props, containsAll([null, null]));
      });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // TestEntity does not have a copyWith method
        expect(true, isTrue);
      });
    });
  });
}