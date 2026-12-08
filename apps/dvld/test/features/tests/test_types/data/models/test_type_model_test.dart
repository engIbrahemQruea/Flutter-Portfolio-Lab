import 'package:dvld/features/tests/test_types/data/models/test_type_model.dart';
import 'package:dvld/features/tests/test_types/data/data_sources/test_type_table.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestTypeModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          TestTypeTable.colId: 1,
          TestTypeTable.colTitle: 'Vision Test',
          TestTypeTable.colDescription: 'Vision screening test',
          TestTypeTable.colFees: 10.0,
        };

        final model = TestTypeModel.fromMap(map);

        expect(model.testTypeId, equals(1));
        expect(model.testTypeTitle, equals('Vision Test'));
        expect(model.testTypeDescription, equals('Vision screening test'));
        expect(model.testTypeFees, equals(10.0));
      });

      test('creates model with null testTypeId', () {
        final map = {
          TestTypeTable.colTitle: 'Vision Test',
          TestTypeTable.colDescription: 'Vision screening test',
          TestTypeTable.colFees: 10.0,
        };

        final model = TestTypeModel.fromMap(map);

        expect(model.testTypeId, isNull);
        expect(model.testTypeTitle, equals('Vision Test'));
        expect(model.testTypeDescription, equals('Vision screening test'));
        expect(model.testTypeFees, equals(10.0));
      });

      test('handles integer fees correctly', () {
        final map = {
          TestTypeTable.colId: 1,
          TestTypeTable.colTitle: 'Vision Test',
          TestTypeTable.colDescription: 'Vision screening test',
          TestTypeTable.colFees: 10,
        };

        final model = TestTypeModel.fromMap(map);

        expect(model.testTypeFees, equals(10.0));
        expect(model.testTypeFees, isA<double>());
      });
    });

    group('toMap', () {
      test('returns correct map with all fields', () {
        final model = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final map = model.toMap();

        expect(map[TestTypeTable.colId], equals(1));
        expect(map[TestTypeTable.colTitle], equals('Vision Test'));
        expect(map[TestTypeTable.colDescription], equals('Vision screening test'));
        expect(map[TestTypeTable.colFees], equals(10.0));
      });

      test('excludes testTypeId when null', () {
        final model = TestTypeModel(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final map = model.toMap();

        expect(map.containsKey(TestTypeTable.colId), isFalse);
        expect(map[TestTypeTable.colTitle], equals('Vision Test'));
        expect(map[TestTypeTable.colDescription], equals('Vision screening test'));
        expect(map[TestTypeTable.colFees], equals(10.0));
      });
    });

    group('fromEntity', () {
      test('creates model from entity with all fields', () {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model = TestTypeModel.fromEntity(entity);

        expect(model.testTypeId, equals(1));
        expect(model.testTypeTitle, equals('Vision Test'));
        expect(model.testTypeDescription, equals('Vision screening test'));
        expect(model.testTypeFees, equals(10.0));
      });

      test('creates model from entity with null testTypeId', () {
        final entity = TestTypeEntity(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model = TestTypeModel.fromEntity(entity);

        expect(model.testTypeId, isNull);
        expect(model.testTypeTitle, equals('Vision Test'));
        expect(model.testTypeDescription, equals('Vision screening test'));
        expect(model.testTypeFees, equals(10.0));
      });

      test('creates model from empty entity', () {
        final entity = TestTypeEntity.empty();

        final model = TestTypeModel.fromEntity(entity);

        expect(model.testTypeId, isNull);
        expect(model.testTypeTitle, equals(''));
        expect(model.testTypeDescription, equals(''));
        expect(model.testTypeFees, equals(0));
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity = model.mapToEntity();

        expect(entity.testTypeId, equals(1));
        expect(entity.testTypeTitle, equals('Vision Test'));
        expect(entity.testTypeDescription, equals('Vision screening test'));
        expect(entity.testTypeFees, equals(10.0));
      });

      test('returns equivalent entity with null testTypeId', () {
        final model = TestTypeModel(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity = model.mapToEntity();

        expect(entity.testTypeId, isNull);
        expect(entity.testTypeTitle, equals('Vision Test'));
        expect(entity.testTypeDescription, equals('Vision screening test'));
        expect(entity.testTypeFees, equals(10.0));
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('entity -> model -> entity preserves data', () {
        final originalEntity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model = TestTypeModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.testTypeId, equals(originalEntity.testTypeId));
        expect(reconstructedEntity.testTypeTitle, equals(originalEntity.testTypeTitle));
        expect(reconstructedEntity.testTypeDescription, equals(originalEntity.testTypeDescription));
        expect(reconstructedEntity.testTypeFees, equals(originalEntity.testTypeFees));
      });

      test('entity -> model -> entity preserves null testTypeId', () {
        final originalEntity = TestTypeEntity(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model = TestTypeModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.testTypeId, isNull);
        expect(reconstructedEntity.testTypeTitle, equals(originalEntity.testTypeTitle));
        expect(reconstructedEntity.testTypeDescription, equals(originalEntity.testTypeDescription));
        expect(reconstructedEntity.testTypeFees, equals(originalEntity.testTypeFees));
      });

      test('model -> map -> model preserves data', () {
        final originalModel = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final map = originalModel.toMap();
        final reconstructedModel = TestTypeModel.fromMap(map);

        expect(reconstructedModel.testTypeId, equals(originalModel.testTypeId));
        expect(reconstructedModel.testTypeTitle, equals(originalModel.testTypeTitle));
        expect(reconstructedModel.testTypeDescription, equals(originalModel.testTypeDescription));
        expect(reconstructedModel.testTypeFees, equals(originalModel.testTypeFees));
      });

      test('model -> map -> model preserves null testTypeId', () {
        final originalModel = TestTypeModel(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final map = originalModel.toMap();
        final reconstructedModel = TestTypeModel.fromMap(map);

        expect(reconstructedModel.testTypeId, isNull);
        expect(reconstructedModel.testTypeTitle, equals(originalModel.testTypeTitle));
        expect(reconstructedModel.testTypeDescription, equals(originalModel.testTypeDescription));
        expect(reconstructedModel.testTypeFees, equals(originalModel.testTypeFees));
      });
    });

    group('Equality', () {
      test('equal models are equal', () {
        final model1 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model2 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(model1, equals(model2));
      });

      test('models with different testTypeId are not equal', () {
        final model1 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model2 = TestTypeModel(
          testTypeId: 2,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different testTypeTitle are not equal', () {
        final model1 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model2 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Written Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different testTypeDescription are not equal', () {
        final model1 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model2 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Written exam',
          testTypeFees: 10.0,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different testTypeFees are not equal', () {
        final model1 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final model2 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 15.0,
        );

        expect(model1, isNot(equals(model2)));
      });
    });

    group('Props', () {
      test('props contains all properties in correct order', () {
        final model = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(model.props, equals([
          1,
          'Vision Test',
          'Vision screening test',
          10.0,
        ]));
      });

      test('props contains null for testTypeId when null', () {
        final model = TestTypeModel(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(model.props, contains(null));
      });
    });
  });
}