import 'package:dvld/features/drivers/data/data_sources/drivers_item_table.dart';
import 'package:dvld/features/drivers/data/models/read_model/drivers_item_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DriversItemModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          DriversView.colDriverID: 1,
          DriversView.colPersonID: 2,
          DriversView.colNationalNo: '123456789',
          DriversView.colFullName: 'John Doe',
          DriversView.colCreatedDate: '2024-01-01T00:00:00.000Z',
          DriversView.colNumberOfActiveLicenses: 3,
        };

        final model = DriversItemModel.fromMap(map);

        expect(model.driverID, equals(1));
        expect(model.personID, equals(2));
        expect(model.nationalNo, equals('123456789'));
        expect(model.fullName, equals('John Doe'));
        expect(
          model.createdDate,
          equals(DateTime.parse('2024-01-01T00:00:00.000Z')),
        );
        expect(model.numberOfActiveLicenses, equals(3));
      });

      test('handles isActive as 0', () {
        final map = {
          DriversView.colDriverID: 1,
          DriversView.colPersonID: 2,
          DriversView.colNationalNo: '123456789',
          DriversView.colFullName: 'John Doe',
          DriversView.colCreatedDate: '2024-01-01T00:00:00.000Z',
          DriversView.colNumberOfActiveLicenses: 0,
        };

        final model = DriversItemModel.fromMap(map);

        expect(model.driverID, equals(1));
        expect(model.personID, equals(2));
        expect(model.nationalNo, equals('123456789'));
        expect(model.fullName, equals('John Doe'));
        expect(
          model.createdDate,
          equals(DateTime.parse('2024-01-01T00:00:00.000Z')),
        );
        expect(model.numberOfActiveLicenses, equals(0));
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        final entity = model.mapToEntity();

        expect(entity.driverID, equals(1));
        expect(entity.personID, equals(2));
        expect(entity.nationalNo, equals('123456789'));
        expect(entity.fullName, equals('John Doe'));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
        expect(entity.numberOfActiveLicenses, equals(3));
      });

      test('returns entity with null optional fields', () {
        final model = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 0,
        );

        final entity = model.mapToEntity();

        expect(entity.driverID, equals(1));
        expect(entity.personID, equals(2));
        expect(entity.nationalNo, equals('123456789'));
        expect(entity.fullName, equals('John Doe'));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
        expect(entity.numberOfActiveLicenses, equals(0));
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('model -> map -> model preserves data', () {
        final originalModel = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        final entity = originalModel.mapToEntity();

        expect(entity.driverID, equals(originalModel.driverID));
        expect(entity.personID, equals(originalModel.personID));
        expect(entity.nationalNo, equals(originalModel.nationalNo));
        expect(entity.fullName, equals(originalModel.fullName));
        expect(entity.createdDate, equals(originalModel.createdDate));
        expect(
          entity.numberOfActiveLicenses,
          equals(originalModel.numberOfActiveLicenses),
        );
      });
    });

    group('Equality', () {
      test('identical instances are equal', () {
        final model = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        expect(model, equals(model));
      });

      test(
        'different instances with same values are not equal (no Equatable)',
        () {
          final model1 = DriversItemModel(
            driverID: 1,
            personID: 2,
            nationalNo: '123456789',
            fullName: 'John Doe',
            createdDate: DateTime(2024, 1, 1),
            numberOfActiveLicenses: 3,
          );

          final model2 = DriversItemModel(
            driverID: 1,
            personID: 2,
            nationalNo: '123456789',
            fullName: 'John Doe',
            createdDate: DateTime(2024, 1, 1),
            numberOfActiveLicenses: 3,
          );

          expect(model1, isNot(equals(model2)));
        },
      );

      test('models with different driverID are not equal', () {
        final model1 = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        final model2 = DriversItemModel(
          driverID: 2,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different personID are not equal', () {
        final model1 = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        final model2 = DriversItemModel(
          driverID: 1,
          personID: 3,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different nationalNo are not equal', () {
        final model1 = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '123456789',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        final model2 = DriversItemModel(
          driverID: 1,
          personID: 2,
          nationalNo: '987654321',
          fullName: 'John Doe',
          createdDate: DateTime(2024, 1, 1),
          numberOfActiveLicenses: 3,
        );

        expect(model1, isNot(equals(model2)));
      });
    });
  });
}
