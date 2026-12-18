import 'package:dvld/core/mapper_to_entity/data_mapper.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_table.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/detain_licenses_model.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DetainedLicensesModel', () {
    late DateTime tDetainDate;
    late DateTime tReleaseDate;
    late DetainedLicensesModel tFullModel;
    late DetainLicensesEntity tFullEntity;
    late Map<String, dynamic> tFullMap;

    setUp(() {
      tDetainDate = DateTime(2024, 5, 10, 14, 30, 0);
      tReleaseDate = DateTime(2024, 6, 1, 9, 15, 0);

      tFullModel = DetainedLicensesModel(
        detainLicenseID: 12,
        licenseID: 27,
        fineFees: 150.5,
        detainDate: tDetainDate,
        isReleased: 1,
        createdByUserID: 1,
        releaseDate: tReleaseDate,
        releasedByUserID: 5,
        releasedByApplicationID: 130,
      );

      tFullEntity = DetainLicensesEntity(
        detainLicenseID: 12,
        licenseID: 27,
        fineFees: 150.5,
        detainDate: tDetainDate,
        isReleased: 1,
        createdByUserID: 1,
        releaseDate: tReleaseDate,
        releasedByUserID: 5,
        releasedByApplicationID: 130,
      );

      tFullMap = {
        DetainedLicensesTable.colDetainID: 12,
        DetainedLicensesTable.colLicenseID: 27,
        DetainedLicensesTable.colFineFees: 150.5,
        DetainedLicensesTable.colDetainDate: tDetainDate.toIso8601String(),
        DetainedLicensesTable.colCreatedByUserID: 1,
        DetainedLicensesTable.colIsReleased: 1,
        DetainedLicensesTable.colReleaseDate: tReleaseDate.toIso8601String(),
        DetainedLicensesTable.colReleasedByUserID: 5,
        DetainedLicensesTable.colReleaseApplicationID: 130,
      };
    });

    group('Inheritance and Entity Relationship', () {
      test('should be a subclass of DataMapper<DetainLicensesEntity>', () {
        expect(tFullModel, isA<DataMapper<DetainLicensesEntity>>());
      });

      test('should not extend DetainLicensesEntity directly', () {
        expect(tFullModel, isNot(isA<DetainLicensesEntity>()));
      });
    });

    group('Object Creation', () {
      test(
        'should create an instance with required parameters and null optional fields',
        () {
          // Arrange & Act
          final model = DetainedLicensesModel(
            licenseID: 27,
            fineFees: 150.5,
            detainDate: tDetainDate,
            createdByUserID: 1,
          );

          // Assert
          expect(model.detainLicenseID, isNull);
          expect(model.licenseID, equals(27));
          expect(model.fineFees, equals(150.5));
          expect(model.detainDate, equals(tDetainDate));
          expect(model.isReleased, isNull);
          expect(model.createdByUserID, equals(1));
          expect(model.releaseDate, isNull);
          expect(model.releasedByUserID, isNull);
          expect(model.releasedByApplicationID, isNull);
        },
      );
    });

    group('fromMap', () {
      test('should return a valid model when map contains all fields', () {
        // Act
        final result = DetainedLicensesModel.fromMap(tFullMap);

        // Assert
        expect(result.detainLicenseID, equals(12));
        expect(result.licenseID, equals(27));
        expect(result.fineFees, equals(150.5));
        expect(result.detainDate, equals(tDetainDate));
        expect(result.isReleased, equals(1));
        expect(result.createdByUserID, equals(1));
        expect(result.releaseDate, equals(tReleaseDate));
        expect(result.releasedByUserID, equals(5));
        expect(result.releasedByApplicationID, equals(130));
      });

      test(
        'should handle null values for nullable release fields in map',
        () {
          // Arrange
          final map = <String, dynamic>{
            DetainedLicensesTable.colDetainID: 14,
            DetainedLicensesTable.colLicenseID: 27,
            DetainedLicensesTable.colFineFees: 300.0,
            DetainedLicensesTable.colDetainDate: tDetainDate.toIso8601String(),
            DetainedLicensesTable.colCreatedByUserID: 1,
            DetainedLicensesTable.colIsReleased: 0,
            DetainedLicensesTable.colReleaseDate: null,
            DetainedLicensesTable.colReleasedByUserID: null,
            DetainedLicensesTable.colReleaseApplicationID: null,
          };

          // Act
          final result = DetainedLicensesModel.fromMap(map);

          // Assert
          expect(result.detainLicenseID, equals(14));
          expect(result.isReleased, equals(0));
          expect(result.releaseDate, isNull);
          expect(result.releasedByUserID, isNull);
          expect(result.releasedByApplicationID, isNull);
        },
      );

      test('should handle missing optional release keys in map', () {
        // Arrange
        final map = <String, dynamic>{
          DetainedLicensesTable.colDetainID: 14,
          DetainedLicensesTable.colLicenseID: 27,
          DetainedLicensesTable.colFineFees: 300.0,
          DetainedLicensesTable.colDetainDate: tDetainDate.toIso8601String(),
          DetainedLicensesTable.colCreatedByUserID: 1,
          DetainedLicensesTable.colIsReleased: 0,
        };

        // Act
        final result = DetainedLicensesModel.fromMap(map);

        // Assert
        expect(result.releaseDate, isNull);
        expect(result.releasedByUserID, isNull);
        expect(result.releasedByApplicationID, isNull);
      });

      test('should convert integer fineFees to double', () {
        // Arrange
        final map = Map<String, dynamic>.from(tFullMap)
          ..[DetainedLicensesTable.colFineFees] = 200;

        // Act
        final result = DetainedLicensesModel.fromMap(map);

        // Assert
        expect(result.fineFees, isA<double>());
        expect(result.fineFees, equals(200.0));
      });

      test('should parse SQLite space-separated date strings', () {
        // Arrange
        final map = Map<String, dynamic>.from(tFullMap)
          ..[DetainedLicensesTable.colDetainDate] = '2023-10-10 09:17:00'
          ..[DetainedLicensesTable.colReleaseDate] = '2023-10-10 09:20:00';

        // Act
        final result = DetainedLicensesModel.fromMap(map);

        // Assert
        expect(result.detainDate, equals(DateTime(2023, 10, 10, 9, 17, 0)));
        expect(result.releaseDate, equals(DateTime(2023, 10, 10, 9, 20, 0)));
      });

      test(
        'should throw TypeError when required or non-nullable cast fields are missing or null',
        () {
          // Missing DetainID
          final missingDetainId = Map<String, dynamic>.from(tFullMap)
            ..remove(DetainedLicensesTable.colDetainID);
          expect(
            () => DetainedLicensesModel.fromMap(missingDetainId),
            throwsA(isA<TypeError>()),
          );

          // Null IsReleased (cast as non-nullable int in implementation)
          final nullIsReleased = Map<String, dynamic>.from(tFullMap)
            ..[DetainedLicensesTable.colIsReleased] = null;
          expect(
            () => DetainedLicensesModel.fromMap(nullIsReleased),
            throwsA(isA<TypeError>()),
          );

          // Missing LicenseID
          final missingLicenseId = Map<String, dynamic>.from(tFullMap)
            ..remove(DetainedLicensesTable.colLicenseID);
          expect(
            () => DetainedLicensesModel.fromMap(missingLicenseId),
            throwsA(isA<TypeError>()),
          );

          // Invalid FineFees type
          final invalidFineFees = Map<String, dynamic>.from(tFullMap)
            ..[DetainedLicensesTable.colFineFees] = '150.5';
          expect(
            () => DetainedLicensesModel.fromMap(invalidFineFees),
            throwsA(isA<TypeError>()),
          );
        },
      );

      test('should throw FormatException when date strings are invalid', () {
        // Invalid DetainDate
        final invalidDetainDate = Map<String, dynamic>.from(tFullMap)
          ..[DetainedLicensesTable.colDetainDate] = 'not-a-date';
        expect(
          () => DetainedLicensesModel.fromMap(invalidDetainDate),
          throwsFormatException,
        );

        // Invalid ReleaseDate
        final invalidReleaseDate = Map<String, dynamic>.from(tFullMap)
          ..[DetainedLicensesTable.colReleaseDate] = 'invalid-release-date';
        expect(
          () => DetainedLicensesModel.fromMap(invalidReleaseDate),
          throwsFormatException,
        );
      });
    });

    group('toMap', () {
      test(
        'should return map with exact table keys and serialized values when all fields are non-null',
        () {
          // Act
          final result = tFullModel.toMap();

          // Assert
          expect(result, equals(tFullMap));
          expect(
            result.keys,
            unorderedEquals([
              DetainedLicensesTable.colDetainID,
              DetainedLicensesTable.colLicenseID,
              DetainedLicensesTable.colFineFees,
              DetainedLicensesTable.colDetainDate,
              DetainedLicensesTable.colCreatedByUserID,
              DetainedLicensesTable.colIsReleased,
              DetainedLicensesTable.colReleaseDate,
              DetainedLicensesTable.colReleasedByUserID,
              DetainedLicensesTable.colReleaseApplicationID,
            ]),
          );
          expect(
            result[DetainedLicensesTable.colDetainDate],
            equals(tDetainDate.toIso8601String()),
          );
          expect(
            result[DetainedLicensesTable.colReleaseDate],
            equals(tReleaseDate.toIso8601String()),
          );
        },
      );

      test('should omit nullable keys when their values are null', () {
        // Arrange
        final model = DetainedLicensesModel(
          licenseID: 27,
          fineFees: 150.5,
          detainDate: tDetainDate,
          createdByUserID: 1,
        );

        // Act
        final result = model.toMap();

        // Assert
        expect(
          result,
          equals({
            DetainedLicensesTable.colLicenseID: 27,
            DetainedLicensesTable.colFineFees: 150.5,
            DetainedLicensesTable.colDetainDate: tDetainDate.toIso8601String(),
            DetainedLicensesTable.colCreatedByUserID: 1,
          }),
        );
        expect(
          result.containsKey(DetainedLicensesTable.colDetainID),
          isFalse,
        );
        expect(
          result.containsKey(DetainedLicensesTable.colIsReleased),
          isFalse,
        );
        expect(
          result.containsKey(DetainedLicensesTable.colReleaseDate),
          isFalse,
        );
        expect(
          result.containsKey(DetainedLicensesTable.colReleasedByUserID),
          isFalse,
        );
        expect(
          result.containsKey(DetainedLicensesTable.colReleaseApplicationID),
          isFalse,
        );
      });
    });

    group('Entity Conversion', () {
      test(
        'fromEntity should copy all properties when all fields are populated',
        () {
          // Act
          final result = DetainedLicensesModel.fromEntity(tFullEntity);

          // Assert
          expect(result.detainLicenseID, equals(tFullEntity.detainLicenseID));
          expect(result.licenseID, equals(tFullEntity.licenseID));
          expect(result.fineFees, equals(tFullEntity.fineFees));
          expect(result.detainDate, equals(tFullEntity.detainDate));
          expect(result.isReleased, equals(tFullEntity.isReleased));
          expect(result.createdByUserID, equals(tFullEntity.createdByUserID));
          expect(result.releaseDate, equals(tFullEntity.releaseDate));
          expect(
            result.releasedByUserID,
            equals(tFullEntity.releasedByUserID),
          );
          expect(
            result.releasedByApplicationID,
            equals(tFullEntity.releasedByApplicationID),
          );
        },
      );

      test('fromEntity should preserve null values for nullable properties', () {
        // Arrange
        final entity = DetainLicensesEntity(
          licenseID: 27,
          fineFees: 100.0,
          detainDate: tDetainDate,
          createdByUserID: 1,
        );

        // Act
        final result = DetainedLicensesModel.fromEntity(entity);

        // Assert
        expect(result.detainLicenseID, isNull);
        expect(result.licenseID, equals(27));
        expect(result.fineFees, equals(100.0));
        expect(result.detainDate, equals(tDetainDate));
        expect(result.isReleased, isNull);
        expect(result.createdByUserID, equals(1));
        expect(result.releaseDate, isNull);
        expect(result.releasedByUserID, isNull);
        expect(result.releasedByApplicationID, isNull);
      });

      test(
        'mapToEntity should convert full model to matching DetainLicensesEntity',
        () {
          // Act
          final result = tFullModel.mapToEntity();

          // Assert
          expect(result, equals(tFullEntity));
        },
      );

      test(
        'mapToEntity should preserve null values for nullable properties',
        () {
          // Arrange
          final model = DetainedLicensesModel(
            licenseID: 27,
            fineFees: 100.0,
            detainDate: tDetainDate,
            createdByUserID: 1,
          );

          // Act
          final result = model.mapToEntity();

          // Assert
          expect(
            result,
            equals(
              DetainLicensesEntity(
                licenseID: 27,
                fineFees: 100.0,
                detainDate: tDetainDate,
                createdByUserID: 1,
              ),
            ),
          );
        },
      );

      test(
        'bidirectional conversion Entity -> Model -> Entity preserves all data',
        () {
          // Arrange
          final minimalEntity = DetainLicensesEntity(
            licenseID: 27,
            fineFees: 250.0,
            detainDate: tDetainDate,
            createdByUserID: 3,
          );

          // Act
          final roundTripFull =
              DetainedLicensesModel.fromEntity(tFullEntity).mapToEntity();
          final roundTripMinimal =
              DetainedLicensesModel.fromEntity(minimalEntity).mapToEntity();

          // Assert
          expect(roundTripFull, equals(tFullEntity));
          expect(roundTripMinimal, equals(minimalEntity));
        },
      );
    });

    group('Round-Trip Serialization', () {
      test(
        'Model -> toMap -> fromMap preserves all properties when non-nullable map fields are present',
        () {
          // Act
          final map = tFullModel.toMap();
          final reconstructed = DetainedLicensesModel.fromMap(map);

          // Assert
          expect(
            reconstructed.detainLicenseID,
            equals(tFullModel.detainLicenseID),
          );
          expect(reconstructed.licenseID, equals(tFullModel.licenseID));
          expect(reconstructed.fineFees, equals(tFullModel.fineFees));
          expect(reconstructed.detainDate, equals(tFullModel.detainDate));
          expect(reconstructed.isReleased, equals(tFullModel.isReleased));
          expect(
            reconstructed.createdByUserID,
            equals(tFullModel.createdByUserID),
          );
          expect(reconstructed.releaseDate, equals(tFullModel.releaseDate));
          expect(
            reconstructed.releasedByUserID,
            equals(tFullModel.releasedByUserID),
          );
          expect(
            reconstructed.releasedByApplicationID,
            equals(tFullModel.releasedByApplicationID),
          );
        },
      );

      test(
        'Model -> toMap -> fromMap preserves null release fields when detainLicenseID and isReleased are set',
        () {
          // Arrange
          final unreleasedModel = DetainedLicensesModel(
            detainLicenseID: 14,
            licenseID: 27,
            fineFees: 300.0,
            detainDate: tDetainDate,
            isReleased: 0,
            createdByUserID: 1,
          );

          // Act
          final reconstructed = DetainedLicensesModel.fromMap(
            unreleasedModel.toMap(),
          );

          // Assert
          expect(reconstructed.detainLicenseID, equals(14));
          expect(reconstructed.licenseID, equals(27));
          expect(reconstructed.fineFees, equals(300.0));
          expect(reconstructed.detainDate, equals(tDetainDate));
          expect(reconstructed.isReleased, equals(0));
          expect(reconstructed.createdByUserID, equals(1));
          expect(reconstructed.releaseDate, isNull);
          expect(reconstructed.releasedByUserID, isNull);
          expect(reconstructed.releasedByApplicationID, isNull);
        },
      );

      test(
        'Model -> toMap -> fromMap throws TypeError when detainLicenseID or isReleased is null because toMap omits them while fromMap requires int',
        () {
          // Arrange
          final modelWithoutIds = DetainedLicensesModel(
            licenseID: 27,
            fineFees: 300.0,
            detainDate: tDetainDate,
            createdByUserID: 1,
          );

          // Act & Assert
          expect(
            () => DetainedLicensesModel.fromMap(modelWithoutIds.toMap()),
            throwsA(isA<TypeError>()),
          );
        },
      );
    });
  });
}
