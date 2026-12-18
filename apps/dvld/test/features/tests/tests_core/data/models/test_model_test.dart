import 'package:dvld/features/tests/tests_core/data/models/test_model.dart';
import 'package:dvld/features/tests/tests_core/data/data_sources/test_table.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          TestTable.colId: 1,
          TestTable.colAppointmentId: 2,
          TestTable.colResult: 1,
          TestTable.colNotes: 'Test passed',
          TestTable.colCreatedByUserId: 3,
        };

        final model = TestModel.fromMap(map);

        expect(model.testID, equals(1));
        expect(model.testAppointmentId, equals(2));
        expect(model.testResult, equals(TestResult.pass));
        expect(model.notes, equals('Test passed'));
        expect(model.createdByUserId, equals(3));
      });

      test('creates model with null testID', () {
        final map = {
          TestTable.colAppointmentId: 2,
          TestTable.colResult: 0,
          TestTable.colNotes: null,
          TestTable.colCreatedByUserId: 3,
        };

        final model = TestModel.fromMap(map);

        expect(model.testID, isNull);
        expect(model.testAppointmentId, equals(2));
        expect(model.testResult, equals(TestResult.fail));
        expect(model.notes, isNull);
        expect(model.createdByUserId, equals(3));
      });

      test('creates model with null notes', () {
        final map = {
          TestTable.colId: 1,
          TestTable.colAppointmentId: 2,
          TestTable.colResult: 1,
          TestTable.colNotes: null,
          TestTable.colCreatedByUserId: 3,
        };

        final model = TestModel.fromMap(map);

        expect(model.notes, isNull);
      });

      test('creates model with fail result', () {
        final map = {
          TestTable.colId: 1,
          TestTable.colAppointmentId: 2,
          TestTable.colResult: 0,
          TestTable.colNotes: 'Test failed',
          TestTable.colCreatedByUserId: 3,
        };

        final model = TestModel.fromMap(map);

        expect(model.testResult, equals(TestResult.fail));
      });
    });

    group('toMap', () {
      test('returns correct map with all fields', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 3,
        );

        final map = model.toMap();

        expect(map[TestTable.colId], equals(1));
        expect(map[TestTable.colAppointmentId], equals(2));
        expect(map[TestTable.colResult], equals(1));
        expect(map[TestTable.colNotes], equals('Test passed'));
        expect(map[TestTable.colCreatedByUserId], equals(3));
      });

      test('excludes testID when null', () {
        final model = TestModel(
          testAppointmentId: 2,
          testResult: TestResult.fail,
          notes: 'Test failed',
          createdByUserId: 3,
        );

        final map = model.toMap();

        expect(map.containsKey(TestTable.colId), isFalse);
        expect(map[TestTable.colAppointmentId], equals(2));
        expect(map[TestTable.colResult], equals(0));
        expect(map[TestTable.colNotes], equals('Test failed'));
        expect(map[TestTable.colCreatedByUserId], equals(3));
      });

      test('includes null notes in map', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: null,
          createdByUserId: 3,
        );

        final map = model.toMap();

        expect(map[TestTable.colNotes], isNull);
      });
    });

    group('fromEntity', () {
      test('creates model from entity with all fields', () {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 3,
        );

        final model = TestModel.fromEntity(entity);

        expect(model.testID, equals(1));
        expect(model.testAppointmentId, equals(2));
        expect(model.testResult, equals(TestResult.pass));
        expect(model.notes, equals('Test passed'));
        expect(model.createdByUserId, equals(3));
      });

      test('creates model from entity with null fields', () {
        final entity = TestEntity(
          testID: null,
          testAppointmentId: 2,
          testResult: TestResult.fail,
          notes: null,
          createdByUserId: 3,
        );

        final model = TestModel.fromEntity(entity);

        expect(model.testID, isNull);
        expect(model.testAppointmentId, equals(2));
        expect(model.testResult, equals(TestResult.fail));
        expect(model.notes, isNull);
        expect(model.createdByUserId, equals(3));
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 3,
        );

        final entity = model.mapToEntity();

        expect(entity.testID, equals(1));
        expect(entity.testAppointmentId, equals(2));
        expect(entity.testResult, equals(TestResult.pass));
        expect(entity.notes, equals('Test passed'));
        expect(entity.createdByUserId, equals(3));
      });

      test('returns equivalent entity with null fields', () {
        final model = TestModel(
          testID: null,
          testAppointmentId: 2,
          testResult: TestResult.fail,
          notes: null,
          createdByUserId: 3,
        );

        final entity = model.mapToEntity();

        expect(entity.testID, isNull);
        expect(entity.testAppointmentId, equals(2));
        expect(entity.testResult, equals(TestResult.fail));
        expect(entity.notes, isNull);
        expect(entity.createdByUserId, equals(3));
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('entity -> model -> entity preserves data', () {
        final originalEntity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 3,
        );

        final model = TestModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.testID, equals(originalEntity.testID));
        expect(reconstructedEntity.testAppointmentId, equals(originalEntity.testAppointmentId));
        expect(reconstructedEntity.testResult, equals(originalEntity.testResult));
        expect(reconstructedEntity.notes, equals(originalEntity.notes));
        expect(reconstructedEntity.createdByUserId, equals(originalEntity.createdByUserId));
      });

      test('entity -> model -> entity preserves null fields', () {
        final originalEntity = TestEntity(
          testID: null,
          testAppointmentId: 2,
          testResult: TestResult.fail,
          notes: null,
          createdByUserId: 3,
        );

        final model = TestModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.testID, isNull);
        expect(reconstructedEntity.testAppointmentId, equals(originalEntity.testAppointmentId));
        expect(reconstructedEntity.testResult, equals(originalEntity.testResult));
        expect(reconstructedEntity.notes, isNull);
        expect(reconstructedEntity.createdByUserId, equals(originalEntity.createdByUserId));
      });

      test('model -> map -> model preserves data', () {
        final originalModel = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test passed',
          createdByUserId: 3,
        );

        final map = originalModel.toMap();
        final reconstructedModel = TestModel.fromMap(map);

        expect(reconstructedModel.testID, equals(originalModel.testID));
        expect(reconstructedModel.testAppointmentId, equals(originalModel.testAppointmentId));
        expect(reconstructedModel.testResult, equals(originalModel.testResult));
        expect(reconstructedModel.notes, equals(originalModel.notes));
        expect(reconstructedModel.createdByUserId, equals(originalModel.createdByUserId));
      });

      test('model -> map -> model preserves null fields', () {
        final originalModel = TestModel(
          testAppointmentId: 2,
          testResult: TestResult.fail,
          notes: null,
          createdByUserId: 3,
        );

        final map = originalModel.toMap();
        final reconstructedModel = TestModel.fromMap(map);

        expect(reconstructedModel.testID, isNull);
        expect(reconstructedModel.testAppointmentId, equals(originalModel.testAppointmentId));
        expect(reconstructedModel.testResult, equals(originalModel.testResult));
        expect(reconstructedModel.notes, isNull);
        expect(reconstructedModel.createdByUserId, equals(originalModel.createdByUserId));
      });
    });

    group('copyWith', () {
      test('returns new model with updated fields', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Original notes',
          createdByUserId: 3,
        );

        final updated = model.copyWith(
          testID: 5,
          notes: 'Updated notes',
          testResult: TestResult.fail,
        );

        expect(updated.testID, equals(5));
        expect(updated.notes, equals('Updated notes'));
        expect(updated.testResult, equals(TestResult.fail));
        expect(updated.testAppointmentId, equals(2));
        expect(updated.createdByUserId, equals(3));
      });

      test('returns same model when no fields provided', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test notes',
          createdByUserId: 3,
        );

        final copied = model.copyWith();

        expect(copied.testID, equals(model.testID));
        expect(copied.testAppointmentId, equals(model.testAppointmentId));
        expect(copied.testResult, equals(model.testResult));
        expect(copied.notes, equals(model.notes));
        expect(copied.createdByUserId, equals(model.createdByUserId));
      });

      test('copyWith uses ?? so null notes retains original value', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Some notes',
          createdByUserId: 3,
        );

        // copyWith uses ?? which treats null as "not provided"
        // so passing null for notes will keep the original value
        final updated = model.copyWith(notes: null);

        expect(updated.notes, equals('Some notes'));
      });
    });

    group('Equality', () {
      test('identical instances are equal', () {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test',
          createdByUserId: 3,
        );

        expect(model, equals(model));
      });

      test('different instances with same values are not equal (no Equatable)', () {
        final model1 = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test',
          createdByUserId: 3,
        );

        final model2 = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test',
          createdByUserId: 3,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different testID are not equal', () {
        final model1 = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test',
          createdByUserId: 3,
        );

        final model2 = TestModel(
          testID: 2,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test',
          createdByUserId: 3,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different testResult are not equal', () {
        final model1 = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test',
          createdByUserId: 3,
        );

        final model2 = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.fail,
          notes: 'Test',
          createdByUserId: 3,
        );

        expect(model1, isNot(equals(model2)));
      });
    });
  });
}