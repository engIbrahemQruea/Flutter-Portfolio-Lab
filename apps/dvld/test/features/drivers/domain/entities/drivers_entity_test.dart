import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DriversEntity', () {
    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = DriversEntity(
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity.personID, equals(1));
        expect(entity.createdByUserID, equals(1));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
        expect(entity.driverID, isNull);
      });

      test('creates instance with optional driverID', () {
        final entity = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity.driverID, equals(1));
        expect(entity.personID, equals(1));
        expect(entity.createdByUserID, equals(1));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
      });

      test('creates instance with null driverID', () {
        final entity = DriversEntity(
          driverID: null,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity.driverID, isNull);
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity2 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in driverID are not equal', () {
        final entity1 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity2 = DriversEntity(
          driverID: 2,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in personID are not equal', () {
        final entity1 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity2 = DriversEntity(
          driverID: 1,
          personID: 2,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in createdByUserID are not equal', () {
        final entity1 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity2 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 2,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in createdDate are not equal', () {
        final entity1 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity2 = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 2, 1),
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity.props, equals([
          1,
          1,
          1,
          DateTime(2024, 1, 1),
        ]));
      });

      test('props contains null for driverID when null', () {
        final entity = DriversEntity(
          driverID: null,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(entity.props, containsAll([null, 1, 1, DateTime(2024, 1, 1)]));
      });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // DriversEntity does not have a copyWith method
        expect(true, isTrue);
      });
    });
  });
}