import 'package:dvld/core/helpers/extensions_x/date_time_storage.dart';
import 'package:dvld/core/mapper_to_entity/data_mapper.dart';
import 'package:dvld/features/licenses/international_license/data/data_sources/international_licenses_table.dart';
import 'package:dvld/features/licenses/international_license/data/models/international_license_model.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InternationalLicenseModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          InternationalLicensesTable.colInternationalLicenseID: 1,
          InternationalLicensesTable.colApplicationID: 10,
          InternationalLicensesTable.colDriverID: 5,
          InternationalLicensesTable.colIssuedUsingLocalLicenseID: 1,
          InternationalLicensesTable.colIssueDate: '2024-01-01T00:00:00.000Z',
          InternationalLicensesTable.colExpirationDate: '2034-01-01T00:00:00.000Z',
          InternationalLicensesTable.colIsActive: 1,
          InternationalLicensesTable.colCreatedByUserID: 1,
        };

        final model = InternationalLicenseModel.fromMap(map);

        expect(model.internationalLicenseId, equals(1));
        expect(model.applicationId, equals(10));
        expect(model.driverId, equals(5));
        expect(model.issuedUsingLocalLicenseId, equals(1));
        expect(model.issueDate, equals(DateTime.parse('2024-01-01T00:00:00.000Z').toLocal()));
        expect(model.expirationDate, equals(DateTime.parse('2034-01-01T00:00:00.000Z').toLocal()));
        expect(model.isActive, isTrue);
        expect(model.createdByUserID, equals(1));
      });

      test('creates model with null internationalLicenseId', () {
        final map = {
          InternationalLicensesTable.colApplicationID: 10,
          InternationalLicensesTable.colDriverID: 5,
          InternationalLicensesTable.colIssuedUsingLocalLicenseID: 1,
          InternationalLicensesTable.colIssueDate: '2024-01-01T00:00:00.000Z',
          InternationalLicensesTable.colExpirationDate: '2034-01-01T00:00:00.000Z',
          InternationalLicensesTable.colIsActive: 0,
          InternationalLicensesTable.colCreatedByUserID: 1,
        };

        final model = InternationalLicenseModel.fromMap(map);

        expect(model.internationalLicenseId, isNull);
        expect(model.isActive, isFalse);
      });

      test('handles isActive as true bool', () {
        final map = {
          InternationalLicensesTable.colApplicationID: 10,
          InternationalLicensesTable.colDriverID: 5,
          InternationalLicensesTable.colIssuedUsingLocalLicenseID: 1,
          InternationalLicensesTable.colIssueDate: '2024-01-01T00:00:00.000Z',
          InternationalLicensesTable.colExpirationDate: '2034-01-01T00:00:00.000Z',
          InternationalLicensesTable.colIsActive: true,
          InternationalLicensesTable.colCreatedByUserID: 1,
        };

        final model = InternationalLicenseModel.fromMap(map);

        expect(model.isActive, isTrue);
      });

      test('handles isActive as 1', () {
        final map = {
          InternationalLicensesTable.colApplicationID: 10,
          InternationalLicensesTable.colDriverID: 5,
          InternationalLicensesTable.colIssuedUsingLocalLicenseID: 1,
          InternationalLicensesTable.colIssueDate: '2024-01-01T00:00:00.000Z',
          InternationalLicensesTable.colExpirationDate: '2034-01-01T00:00:00.000Z',
          InternationalLicensesTable.colIsActive: 1,
          InternationalLicensesTable.colCreatedByUserID: 1,
        };

        final model = InternationalLicenseModel.fromMap(map);

        expect(model.isActive, isTrue);
      });

      test('handles isActive as 0', () {
        final map = {
          InternationalLicensesTable.colApplicationID: 10,
          InternationalLicensesTable.colDriverID: 5,
          InternationalLicensesTable.colIssuedUsingLocalLicenseID: 1,
          InternationalLicensesTable.colIssueDate: '2024-01-01T00:00:00.000Z',
          InternationalLicensesTable.colExpirationDate: '2034-01-01T00:00:00.000Z',
          InternationalLicensesTable.colIsActive: 0,
          InternationalLicensesTable.colCreatedByUserID: 1,
        };

        final model = InternationalLicenseModel.fromMap(map);

        expect(model.isActive, isFalse);
      });
    });

    group('toMap', () {
      test('returns correct map with all fields including internationalLicenseId', () {
        final model = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final map = model.toMap();

        expect(map[InternationalLicensesTable.colInternationalLicenseID], equals(1));
        expect(map[InternationalLicensesTable.colApplicationID], equals(10));
        expect(map[InternationalLicensesTable.colDriverID], equals(5));
        expect(map[InternationalLicensesTable.colIssuedUsingLocalLicenseID], equals(1));
        expect(map[InternationalLicensesTable.colIssueDate], equals('2024-01-01T00:00:00.000Z'));
        expect(map[InternationalLicensesTable.colExpirationDate], equals('2034-01-01T00:00:00.000Z'));
        expect(map[InternationalLicensesTable.colIsActive], equals(1));
        expect(map[InternationalLicensesTable.colCreatedByUserID], equals(1));
      });

      test('excludes internationalLicenseId when null', () {
        final model = InternationalLicenseModel(
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final map = model.toMap();

        expect(map.containsKey(InternationalLicensesTable.colInternationalLicenseID), isFalse);
        expect(map[InternationalLicensesTable.colApplicationID], equals(10));
        expect(map[InternationalLicensesTable.colDriverID], equals(5));
        expect(map[InternationalLicensesTable.colIssuedUsingLocalLicenseID], equals(1));
        expect(map[InternationalLicensesTable.colIssueDate], equals('2024-01-01T00:00:00.000Z'));
        expect(map[InternationalLicensesTable.colExpirationDate], equals('2034-01-01T00:00:00.000Z'));
        expect(map[InternationalLicensesTable.colIsActive], equals(1));
        expect(map[InternationalLicensesTable.colCreatedByUserID], equals(1));
      });

      test('stores isActive as 0 when false', () {
        final model = InternationalLicenseModel(
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: false,
          createdByUserID: 1,
        );

        final map = model.toMap();

        expect(map[InternationalLicensesTable.colIsActive], equals(0));
      });
    });

    group('fromEntity', () {
      test('creates model from entity with all fields', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final model = InternationalLicenseModel.fromEntity(entity);

        expect(model.internationalLicenseId, equals(1));
        expect(model.applicationId, equals(10));
        expect(model.driverId, equals(5));
        expect(model.issuedUsingLocalLicenseId, equals(1));
        expect(model.issueDate, equals(DateTime(2024, 1, 1)));
        expect(model.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(model.isActive, isTrue);
        expect(model.createdByUserID, equals(1));
      });

      test('creates model from entity with null fields', () {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: null,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final model = InternationalLicenseModel.fromEntity(entity);

        expect(model.internationalLicenseId, isNull);
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity = model.mapToEntity();

        expect(entity.internationalLicenseId, equals(1));
        expect(entity.applicationId, equals(10));
        expect(entity.driverId, equals(5));
        expect(entity.issuedUsingLocalLicenseId, equals(1));
        expect(entity.issueDate, equals(DateTime(2024, 1, 1)));
        expect(entity.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(entity.isActive, isTrue);
        expect(entity.createdByUserID, equals(1));
      });

      test('returns entity with default internationalLicenseId when null', () {
        final model = InternationalLicenseModel(
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final entity = model.mapToEntity();

        expect(entity.internationalLicenseId, equals(0));
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('entity -> model -> entity preserves data', () {
        final originalEntity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final model = InternationalLicenseModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.internationalLicenseId, equals(originalEntity.internationalLicenseId));
        expect(reconstructedEntity.applicationId, equals(originalEntity.applicationId));
        expect(reconstructedEntity.driverId, equals(originalEntity.driverId));
        expect(reconstructedEntity.issuedUsingLocalLicenseId, equals(originalEntity.issuedUsingLocalLicenseId));
        expect(reconstructedEntity.issueDate, equals(originalEntity.issueDate));
        expect(reconstructedEntity.expirationDate, equals(originalEntity.expirationDate));
        expect(reconstructedEntity.isActive, equals(originalEntity.isActive));
        expect(reconstructedEntity.createdByUserID, equals(originalEntity.createdByUserID));
      });

      test('model -> map -> model preserves data', () {
        final originalModel = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final map = originalModel.toMap();
        final reconstructedModel = InternationalLicenseModel.fromMap(map);

        // The issueDate and expirationDate will be converted through UTC
        // So we compare the values after they go through the round-trip
        expect(reconstructedModel.internationalLicenseId, equals(originalModel.internationalLicenseId));
        expect(reconstructedModel.applicationId, equals(originalModel.applicationId));
        expect(reconstructedModel.driverId, equals(originalModel.driverId));
        expect(reconstructedModel.issuedUsingLocalLicenseId, equals(originalModel.issuedUsingLocalLicenseId));
        expect(reconstructedModel.isActive, equals(originalModel.isActive));
        expect(reconstructedModel.createdByUserID, equals(originalModel.createdByUserID));
        // Dates go through UTC conversion, so compare UTC values
        expect(reconstructedModel.issueDate.toUtc(), equals(originalModel.issueDate.toUtc()));
        expect(reconstructedModel.expirationDate.toUtc(), equals(originalModel.expirationDate.toUtc()));
      });

      test('model -> map -> model preserves null internationalLicenseId', () {
        final originalModel = InternationalLicenseModel(
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final map = originalModel.toMap();
        final reconstructedModel = InternationalLicenseModel.fromMap(map);

        expect(reconstructedModel.internationalLicenseId, isNull);
        expect(reconstructedModel.applicationId, equals(originalModel.applicationId));
        expect(reconstructedModel.driverId, equals(originalModel.driverId));
        expect(reconstructedModel.issuedUsingLocalLicenseId, equals(originalModel.issuedUsingLocalLicenseId));
        expect(reconstructedModel.issueDate.toUtc(), equals(originalModel.issueDate.toUtc()));
        expect(reconstructedModel.expirationDate.toUtc(), equals(originalModel.expirationDate.toUtc()));
        expect(reconstructedModel.isActive, equals(originalModel.isActive));
        expect(reconstructedModel.createdByUserID, equals(originalModel.createdByUserID));
      });
    });

    group('Equality', () {
      test('identical instances are equal', () {
        final model = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(model, equals(model));
      });

      test('different instances with same values are not equal (no Equatable)', () {
        final model1 = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final model2 = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different internationalLicenseId are not equal', () {
        final model1 = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final model2 = InternationalLicenseModel(
          internationalLicenseId: 2,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different isActive are not equal', () {
        final model1 = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        final model2 = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 10,
          driverId: 5,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime.utc(2024, 1, 1),
          expirationDate: DateTime.utc(2034, 1, 1),
          isActive: false,
          createdByUserID: 1,
        );

        expect(model1, isNot(equals(model2)));
      });
    });
  });
}