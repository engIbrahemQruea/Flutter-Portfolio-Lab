import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TestTypeEntity', () {
    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity.testTypeId, equals(1));
        expect(entity.testTypeTitle, equals('Vision Test'));
        expect(entity.testTypeDescription, equals('Vision screening test'));
        expect(entity.testTypeFees, equals(10.0));
      });

      test('creates instance with null testTypeId', () {
        final entity = TestTypeEntity(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity.testTypeId, isNull);
        expect(entity.testTypeTitle, equals('Vision Test'));
        expect(entity.testTypeDescription, equals('Vision screening test'));
        expect(entity.testTypeFees, equals(10.0));
      });

      test('creates instance using empty factory', () {
        final entity = TestTypeEntity.empty();

        expect(entity.testTypeId, isNull);
        expect(entity.testTypeTitle, equals(''));
        expect(entity.testTypeDescription, equals(''));
        expect(entity.testTypeFees, equals(0));
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity2 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in testTypeId are not equal', () {
        final entity1 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity2 = TestTypeEntity(
          testTypeId: 2,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testTypeTitle are not equal', () {
        final entity1 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity2 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Written Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testTypeDescription are not equal', () {
        final entity1 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity2 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Written exam',
          testTypeFees: 10.0,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in testTypeFees are not equal', () {
        final entity1 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        final entity2 = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 15.0,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity.props, equals([
          1,
          'Vision Test',
          'Vision screening test',
          10.0,
        ]));
      });

      test('props contains null for testTypeId when null', () {
        final entity = TestTypeEntity(
          testTypeId: null,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening test',
          testTypeFees: 10.0,
        );

        expect(entity.props, contains(null));
      });

      test('empty factory produces equal instances', () {
        final entity1 = TestTypeEntity.empty();
        final entity2 = TestTypeEntity.empty();

        expect(entity1, equals(entity2));
      });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // TestTypeEntity does not have a copyWith method
        expect(true, isTrue);
      });
    });
  });
}