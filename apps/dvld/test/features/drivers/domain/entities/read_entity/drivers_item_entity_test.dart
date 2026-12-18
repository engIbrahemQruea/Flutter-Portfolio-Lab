import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DriversItemEntity', () {
    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity.driverID, equals(1));
        expect(entity.personID, equals(1));
        expect(entity.nationalNo, equals('123456789'));
        expect(entity.fullName, equals('John Doe'));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
        expect(entity.numberOfActiveLicenses, equals(2));
      });

      test('creates instance with zero active licenses', () {
        final entity = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 0,
        );

        expect(entity.numberOfActiveLicenses, equals(0));
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in driverID are not equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 2,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in personID are not equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in nationalNo are not equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '987654321',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in fullName are not equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'Jane Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in createdDate are not equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 2, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in numberOfActiveLicenses are not equal', () {
        final entity1 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        final entity2 = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = DriversItemEntity(
          driverID: 1,
          personID: 1,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 2,
        );

        expect(entity.props, equals([
          1,
          1,
          '123456789',
          'John Doe',
          DateTime(2024, 1, 1),
          2,
        ]));
      });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // DriversItemEntity does not have a copyWith method
        expect(true, isTrue);
      });
    });
  });
}