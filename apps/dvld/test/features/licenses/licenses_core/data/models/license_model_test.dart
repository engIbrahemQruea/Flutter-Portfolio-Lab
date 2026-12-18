import 'package:dvld/core/mapper_to_entity/data_mapper.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_table.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LicenseModel', () {
    group('fromMap', () {
      test('creates model from map with all fields', () {
        final map = {
          LicenseTable.colId: 1,
          LicenseTable.colApplicationId: 10,
          LicenseTable.colDriverId: 5,
          LicenseTable.colLicenseClass: 1,
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colNotes: 'Test notes',
          LicenseTable.colPaidFees: 100.0,
          LicenseTable.colIsActive: 1,
          LicenseTable.colIssueReason: 1,
          LicenseTable.colCreatedByUserId: 1,
        };

        final model = LicenseModel.fromMap(map);

        expect(model.licenseID, equals(1));
        expect(model.applicationId, equals(10));
        expect(model.driverId, equals(5));
        expect(model.licenseClass, equals(1));
        expect(model.issueDate, equals(DateTime(2024, 1, 1)));
        expect(model.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(model.notes, equals('Test notes'));
        expect(model.paidFees, equals(100.0));
        expect(model.isActive, isTrue);
        expect(model.issueReason, equals(IssueReason.firstTime));
        expect(model.createdByUserId, equals(1));
      });

      test('creates model with null licenseID', () {
        final map = {
          LicenseTable.colApplicationId: 10,
          LicenseTable.colDriverId: 5,
          LicenseTable.colLicenseClass: 1,
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colNotes: null,
          LicenseTable.colPaidFees: 100.0,
          LicenseTable.colIsActive: 1,
          LicenseTable.colIssueReason: 2,
          LicenseTable.colCreatedByUserId: 1,
        };

        final model = LicenseModel.fromMap(map);

        expect(model.licenseID, isNull);
        expect(model.issueReason, equals(IssueReason.renew));
      });

      test('handles int paidFees conversion to double', () {
        final map = {
          LicenseTable.colApplicationId: 10,
          LicenseTable.colDriverId: 5,
          LicenseTable.colLicenseClass: 1,
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colNotes: 'Test',
          LicenseTable.colPaidFees: 100,
          LicenseTable.colIsActive: 1,
          LicenseTable.colIssueReason: 1,
          LicenseTable.colCreatedByUserId: 1,
        };

        final model = LicenseModel.fromMap(map);

        expect(model.paidFees, equals(100.0));
        expect(model.paidFees, isA<double>());
      });

      test('handles isActive as 0', () {
        final map = {
          LicenseTable.colApplicationId: 10,
          LicenseTable.colDriverId: 5,
          LicenseTable.colLicenseClass: 1,
          LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
          LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
          LicenseTable.colNotes: 'Test',
          LicenseTable.colPaidFees: 100.0,
          LicenseTable.colIsActive: 0,
          LicenseTable.colIssueReason: 1,
          LicenseTable.colCreatedByUserId: 1,
        };

        final model = LicenseModel.fromMap(map);

        expect(model.isActive, isFalse);
      });

      test('handles all IssueReason values', () {
        for (final reason in IssueReason.values) {
          final map = {
            LicenseTable.colApplicationId: 10,
            LicenseTable.colDriverId: 5,
            LicenseTable.colLicenseClass: 1,
            LicenseTable.colIssueDate: '2024-01-01T00:00:00.000',
            LicenseTable.colExpirationDate: '2034-01-01T00:00:00.000',
            LicenseTable.colNotes: 'Test',
            LicenseTable.colPaidFees: 100.0,
            LicenseTable.colIsActive: 1,
            LicenseTable.colIssueReason: reason.value,
            LicenseTable.colCreatedByUserId: 1,
          };

          final model = LicenseModel.fromMap(map);

          expect(model.issueReason, equals(reason));
        }
      });
    });

    group('toMap', () {
      test('returns correct map with all fields including licenseID', () {
        final model = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final map = model.toMap();

        expect(map[LicenseTable.colId], equals(1));
        expect(map[LicenseTable.colApplicationId], equals(10));
        expect(map[LicenseTable.colDriverId], equals(5));
        expect(map[LicenseTable.colLicenseClass], equals(1));
        expect(map[LicenseTable.colIssueDate], equals('2024-01-01T00:00:00.000'));
        expect(map[LicenseTable.colExpirationDate], equals('2034-01-01T00:00:00.000'));
        expect(map[LicenseTable.colNotes], equals('Test notes'));
        expect(map[LicenseTable.colPaidFees], equals(100.0));
        expect(map[LicenseTable.colIsActive], equals(1));
        expect(map[LicenseTable.colIssueReason], equals(1));
        expect(map[LicenseTable.colCreatedByUserId], equals(1));
      });

      test('excludes licenseID when null', () {
        final model = LicenseModel(
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final map = model.toMap();

        expect(map.containsKey(LicenseTable.colId), isFalse);
      });

      test('includes null notes in map', () {
        final model = LicenseModel(
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final map = model.toMap();

        expect(map[LicenseTable.colNotes], isNull);
      });

      test('converts isActive to 0 when false', () {
        final model = LicenseModel(
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: false,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final map = model.toMap();

        expect(map[LicenseTable.colIsActive], equals(0));
      });

      test('stores IssueReason value', () {
        final model = LicenseModel(
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.replacementForDamaged,
          createdByUserId: 1,
        );

        final map = model.toMap();

        expect(map[LicenseTable.colIssueReason], equals(3));
      });
    });

    group('fromEntity', () {
      test('creates model from entity with all fields', () {
        final entity = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model = LicenseModel.fromEntity(entity);

        expect(model.licenseID, equals(1));
        expect(model.applicationId, equals(10));
        expect(model.driverId, equals(5));
        expect(model.licenseClass, equals(1));
        expect(model.issueDate, equals(DateTime(2024, 1, 1)));
        expect(model.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(model.notes, equals('Test notes'));
        expect(model.paidFees, equals(100.0));
        expect(model.isActive, isTrue);
        expect(model.issueReason, equals(IssueReason.firstTime));
        expect(model.createdByUserId, equals(1));
      });

      test('creates model from entity with null fields', () {
        final entity = LicenseEntity(
          licenseID: null,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model = LicenseModel.fromEntity(entity);

        expect(model.licenseID, isNull);
        expect(model.notes, isNull);
      });
    });

    group('mapToEntity', () {
      test('returns equivalent entity with all fields', () {
        final model = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final entity = model.mapToEntity();

        expect(entity.licenseID, equals(1));
        expect(entity.applicationId, equals(10));
        expect(entity.driverId, equals(5));
        expect(entity.licenseClass, equals(1));
        expect(entity.issueDate, equals(DateTime(2024, 1, 1)));
        expect(entity.expirationDate, equals(DateTime(2034, 1, 1)));
        expect(entity.notes, equals('Test notes'));
        expect(entity.paidFees, equals(100.0));
        expect(entity.isActive, isTrue);
        expect(entity.issueReason, equals(IssueReason.firstTime));
        expect(entity.createdByUserId, equals(1));
      });

      test('returns equivalent entity with null fields', () {
        final model = LicenseModel(
          licenseID: null,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final entity = model.mapToEntity();

        expect(entity.licenseID, isNull);
        expect(entity.notes, isNull);
      });
    });

    group('Entity Conversion Round-Trip', () {
      test('entity -> model -> entity preserves data', () {
        final originalEntity = LicenseEntity(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model = LicenseModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.licenseID, equals(originalEntity.licenseID));
        expect(reconstructedEntity.applicationId, equals(originalEntity.applicationId));
        expect(reconstructedEntity.driverId, equals(originalEntity.driverId));
        expect(reconstructedEntity.licenseClass, equals(originalEntity.licenseClass));
        expect(reconstructedEntity.issueDate, equals(originalEntity.issueDate));
        expect(reconstructedEntity.expirationDate, equals(originalEntity.expirationDate));
        expect(reconstructedEntity.notes, equals(originalEntity.notes));
        expect(reconstructedEntity.paidFees, equals(originalEntity.paidFees));
        expect(reconstructedEntity.isActive, equals(originalEntity.isActive));
        expect(reconstructedEntity.issueReason, equals(originalEntity.issueReason));
        expect(reconstructedEntity.createdByUserId, equals(originalEntity.createdByUserId));
      });

      test('entity -> model -> entity preserves null fields', () {
        final originalEntity = LicenseEntity(
          licenseID: null,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model = LicenseModel.fromEntity(originalEntity);
        final reconstructedEntity = model.mapToEntity();

        expect(reconstructedEntity.licenseID, isNull);
        expect(reconstructedEntity.notes, isNull);
        expect(reconstructedEntity.applicationId, equals(originalEntity.applicationId));
      });

      test('model -> map -> model preserves data', () {
        final originalModel = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final map = originalModel.toMap();
        final reconstructedModel = LicenseModel.fromMap(map);

        expect(reconstructedModel.licenseID, equals(originalModel.licenseID));
        expect(reconstructedModel.applicationId, equals(originalModel.applicationId));
        expect(reconstructedModel.driverId, equals(originalModel.driverId));
        expect(reconstructedModel.licenseClass, equals(originalModel.licenseClass));
        expect(reconstructedModel.issueDate, equals(originalModel.issueDate));
        expect(reconstructedModel.expirationDate, equals(originalModel.expirationDate));
        expect(reconstructedModel.notes, equals(originalModel.notes));
        expect(reconstructedModel.paidFees, equals(originalModel.paidFees));
        expect(reconstructedModel.isActive, equals(originalModel.isActive));
        expect(reconstructedModel.issueReason, equals(originalModel.issueReason));
        expect(reconstructedModel.createdByUserId, equals(originalModel.createdByUserId));
      });

      test('model -> map -> model preserves null fields', () {
        final originalModel = LicenseModel(
          licenseID: null,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: null,
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final map = originalModel.toMap();
        final reconstructedModel = LicenseModel.fromMap(map);

        expect(reconstructedModel.licenseID, isNull);
        expect(reconstructedModel.notes, isNull);
        expect(reconstructedModel.applicationId, equals(originalModel.applicationId));
      });
    });

    group('copyWith', () {
      test('returns new model with updated fields', () {
        final model = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Original notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final updated = model.copyWith(
          licenseID: 5,
          notes: 'Updated notes',
          issueReason: IssueReason.renew,
          isActive: false,
        );

        expect(updated.licenseID, equals(5));
        expect(updated.notes, equals('Updated notes'));
        expect(updated.issueReason, equals(IssueReason.renew));
        expect(updated.isActive, isFalse);
        expect(updated.applicationId, equals(10));
        expect(updated.driverId, equals(5));
      });

      test('returns same model when no fields provided', () {
        final model = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final copied = model.copyWith();

        expect(copied.licenseID, equals(model.licenseID));
        expect(copied.applicationId, equals(model.applicationId));
        expect(copied.driverId, equals(model.driverId));
        expect(copied.licenseClass, equals(model.licenseClass));
        expect(copied.issueDate, equals(model.issueDate));
        expect(copied.expirationDate, equals(model.expirationDate));
        expect(copied.notes, equals(model.notes));
        expect(copied.paidFees, equals(model.paidFees));
        expect(copied.isActive, equals(model.isActive));
        expect(copied.issueReason, equals(model.issueReason));
        expect(copied.createdByUserId, equals(model.createdByUserId));
      });

      test('copyWith uses ?? so null licenseID retains original value', () {
        final model = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Some notes',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        // copyWith uses ?? which treats null as "not provided"
        // so passing null for licenseID will keep the original value
        final updated = model.copyWith(licenseID: null);

        expect(updated.licenseID, equals(1));
      });
    });

    group('Equality', () {
      test('identical instances are equal', () {
        final model = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(model, equals(model));
      });

      test('different instances with same values are not equal (no Equatable)', () {
        final model1 = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model2 = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          notes: 'Test',
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different licenseID are not equal', () {
        final model1 = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model2 = LicenseModel(
          licenseID: 2,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        expect(model1, isNot(equals(model2)));
      });

      test('models with different issueReason are not equal', () {
        final model1 = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        final model2 = LicenseModel(
          licenseID: 1,
          applicationId: 10,
          driverId: 5,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.renew,
          createdByUserId: 1,
        );

        expect(model1, isNot(equals(model2)));
      });
    });
  });
}