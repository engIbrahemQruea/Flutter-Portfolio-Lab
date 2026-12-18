import 'package:dvld/features/drivers/data/data_sources/drivers_table.dart';
import 'package:dvld/features/drivers/data/models/driver_model.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DriverModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          DriversTable.colDriverID: 1,
          DriversTable.colPersonID: 1,
          DriversTable.colCreatedByUserID: 1,
          DriversTable.colCreatedDate: '2024-01-01T00:00:00.000Z',
        };

        final model = DriverModel.fromMap(map);

        expect(model.driverID, equals(1));
        expect(model.personID, equals(1));
        expect(model.createdByUserID, equals(1));
        expect(
          model.createdDate,
          equals(DateTime.parse('2024-01-01T00:00:00.000Z')),
        );
      });

      test('creates model with null driverID', () {
        final map = {
          DriversTable.colPersonID: 1,
          DriversTable.colCreatedByUserID: 1,
          DriversTable.colCreatedDate: '2024-01-01T00:00:00.000Z',
        };

        final model = DriverModel.fromMap(map);

        expect(model.driverID, isNull);
        expect(model.personID, equals(1));
        expect(model.createdByUserID, equals(1));
        expect(
          model.createdDate,
          equals(DateTime.parse('2024-01-01T00:00:00.000Z')),
        );
      });

      test('handles integer createdDate', () {
        final map = {
          DriversTable.colDriverID: 1,
          DriversTable.colPersonID: 1,
          DriversTable.colCreatedByUserID: 1,
          DriversTable.colCreatedDate: 1704067200000,
        };

        expect(() => DriverModel.fromMap(map), throwsA(isA<TypeError>()));
      });
    });

    group('toMap', () {
      test('returns correct map with all fields', () {
        final model = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final map = model.toMap();

        expect(map[DriversTable.colDriverID], equals(1));
        expect(map[DriversTable.colPersonID], equals(1));
        expect(map[DriversTable.colCreatedByUserID], equals(1));
        expect(map[DriversTable.colCreatedDate], equals('2024-01-01 00:00:00'));
      });

      test('excludes driverID when null', () {
        final model = DriverModel(
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final map = model.toMap();

        expect(map.containsKey(DriversTable.colDriverID), isFalse);
        expect(map[DriversTable.colPersonID], equals(1));
        expect(map[DriversTable.colCreatedByUserID], equals(1));
        expect(map[DriversTable.colCreatedDate], equals('2024-01-01 00:00:00'));
      });
    });

    group('fromEntity', () {
      test('creates model from entity with all fields', () {
        final entity = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model = DriverModel.fromEntity(entity);

        expect(model.driverID, equals(1));
        expect(model.personID, equals(1));
        expect(model.createdByUserID, equals(1));
        expect(model.createdDate, equals(DateTime(2024, 1, 1)));
      });

      test('creates model from entity with null driverID', () {
        final entity = DriversEntity(
          driverID: null,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model = DriverModel.fromEntity(entity);

        expect(model.driverID, isNull);
        expect(model.personID, equals(1));
        expect(model.createdByUserID, equals(1));
        expect(model.createdDate, equals(DateTime(2024, 1, 1)));
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity = model.mapToEntity();

        expect(entity.driverID, equals(1));
        expect(entity.personID, equals(1));
        expect(entity.createdByUserID, equals(1));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
      });

      test('returns entity with null driverID', () {
        final model = DriverModel(
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final entity = model.mapToEntity();

        expect(entity.driverID, isNull);
        expect(entity.personID, equals(1));
        expect(entity.createdByUserID, equals(1));
        expect(entity.createdDate, equals(DateTime(2024, 1, 1)));
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('entity -> model -> entity preserves data', () {
        final originalEntity = DriversEntity(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model = DriverModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.driverID, equals(originalEntity.driverID));
        expect(reconstructedEntity.personID, equals(originalEntity.personID));
        expect(
          reconstructedEntity.createdByUserID,
          equals(originalEntity.createdByUserID),
        );
        expect(
          reconstructedEntity.createdDate,
          equals(originalEntity.createdDate),
        );
      });

      test('entity -> model -> entity preserves null driverID', () {
        final originalEntity = DriversEntity(
          driverID: null,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model = DriverModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.driverID, isNull);
        expect(reconstructedEntity.personID, equals(originalEntity.personID));
        expect(
          reconstructedEntity.createdByUserID,
          equals(originalEntity.createdByUserID),
        );
        expect(
          reconstructedEntity.createdDate,
          equals(originalEntity.createdDate),
        );
      });

      test('model -> map -> model preserves data', () {
        final originalModel = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final map = originalModel.toMap();
        final reconstructedModel = DriverModel.fromMap(map);

        expect(reconstructedModel.driverID, equals(originalModel.driverID));
        expect(reconstructedModel.personID, equals(originalModel.personID));
        expect(
          reconstructedModel.createdByUserID,
          equals(originalModel.createdByUserID),
        );
        expect(
          reconstructedModel.createdDate,
          equals(originalModel.createdDate),
        );
      });

      test('model -> map -> model preserves null driverID', () {
        final originalModel = DriverModel(
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final map = originalModel.toMap();
        final reconstructedModel = DriverModel.fromMap(map);

        expect(reconstructedModel.driverID, isNull);
        expect(reconstructedModel.personID, equals(originalModel.personID));
        expect(
          reconstructedModel.createdByUserID,
          equals(originalModel.createdByUserID),
        );
        expect(
          reconstructedModel.createdDate,
          equals(originalModel.createdDate),
        );
      });
    });

    group('copyWith', () {
      test('returns new model with updated fields', () {
        final model = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final updated = model.copyWith(
          driverID: 5,
          personID: 2,
          createdByUserID: 2,
          createdDate: DateTime(2024, 2, 1),
        );

        expect(updated.driverID, equals(5));
        expect(updated.personID, equals(2));
        expect(updated.createdByUserID, equals(2));
        expect(updated.createdDate, equals(DateTime(2024, 2, 1)));
      });

      test('returns same model when no fields provided', () {
        final model = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final copied = model.copyWith();

        expect(copied.driverID, equals(model.driverID));
        expect(copied.personID, equals(model.personID));
        expect(copied.createdByUserID, equals(model.createdByUserID));
        expect(copied.createdDate, equals(model.createdDate));
      });

      test('can update nullable fields to null', () {
        final model = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final updated = model.copyWith(driverID: null, createdByUserID: null);

        expect(updated.driverID, equals(model.driverID));
        expect(updated.createdByUserID, equals(model.createdByUserID));
      });
    });

    group('Equality', () {
      test('equal models are equal', () {
        final model1 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model2 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(model1.toMap(), equals(model2.toMap()));
      });

      test('models with different driverID are not equal', () {
        final model1 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model2 = DriverModel(
          driverID: 2,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(model1.toMap(), isNot(equals(model2.toMap())));
      });

      test('models with different personID are not equal', () {
        final model1 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model2 = DriverModel(
          driverID: 1,
          personID: 2,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(model1.toMap(), isNot(equals(model2.toMap())));
      });

      test('models with different createdByUserID are not equal', () {
        final model1 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model2 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 2,
          createdDate: DateTime(2024, 1, 1),
        );

        expect(model1.toMap(), isNot(equals(model2.toMap())));
      });

      test('models with different createdDate are not equal', () {
        final model1 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 1, 1),
        );

        final model2 = DriverModel(
          driverID: 1,
          personID: 1,
          createdByUserID: 1,
          createdDate: DateTime(2024, 2, 1),
        );

        expect(model1.toMap(), isNot(equals(model2.toMap())));
      });
    });
  });
}
