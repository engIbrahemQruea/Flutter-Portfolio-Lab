import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DetainLicensesEntity', () {
    late DateTime tDetainDate;
    late DateTime tReleaseDate;
    late DetainLicensesEntity tFullEntity;

    setUp(() {
      tDetainDate = DateTime(2024, 5, 10, 14, 30);
      tReleaseDate = DateTime(2024, 6, 1, 9, 15);
      tFullEntity = DetainLicensesEntity(
        detainLicenseID: 1,
        licenseID: 101,
        fineFees: 150.5,
        detainDate: tDetainDate,
        isReleased: 1,
        createdByUserID: 7,
        releaseDate: tReleaseDate,
        releasedByUserID: 9,
        releasedByApplicationID: 202,
      );
    });

    test('should be a subclass of Equatable', () {
      expect(tFullEntity, isA<Equatable>());
    });

    group('Object Creation', () {
      test(
        'should create an instance with required parameters and default null optional fields',
        () {
          // Arrange & Act
          final entity = DetainLicensesEntity(
            licenseID: 101,
            fineFees: 150.5,
            detainDate: tDetainDate,
            createdByUserID: 7,
          );

          // Assert
          expect(entity.detainLicenseID, isNull);
          expect(entity.licenseID, equals(101));
          expect(entity.fineFees, equals(150.5));
          expect(entity.detainDate, equals(tDetainDate));
          expect(entity.isReleased, isNull);
          expect(entity.createdByUserID, equals(7));
          expect(entity.releaseDate, isNull);
          expect(entity.releasedByUserID, isNull);
          expect(entity.releasedByApplicationID, isNull);
        },
      );

      test(
        'should create an instance with all required and optional parameters',
        () {
          // Assert
          expect(tFullEntity.detainLicenseID, equals(1));
          expect(tFullEntity.licenseID, equals(101));
          expect(tFullEntity.fineFees, equals(150.5));
          expect(tFullEntity.detainDate, equals(tDetainDate));
          expect(tFullEntity.isReleased, equals(1));
          expect(tFullEntity.createdByUserID, equals(7));
          expect(tFullEntity.releaseDate, equals(tReleaseDate));
          expect(tFullEntity.releasedByUserID, equals(9));
          expect(tFullEntity.releasedByApplicationID, equals(202));
        },
      );

      test(
        'should accept explicit null values for all nullable properties',
        () {
          // Arrange & Act
          final entity = DetainLicensesEntity(
            detainLicenseID: null,
            licenseID: 101,
            fineFees: 0.0,
            detainDate: tDetainDate,
            isReleased: null,
            createdByUserID: 7,
            releaseDate: null,
            releasedByUserID: null,
            releasedByApplicationID: null,
          );

          // Assert
          expect(entity.detainLicenseID, isNull);
          expect(entity.fineFees, equals(0.0));
          expect(entity.isReleased, isNull);
          expect(entity.releaseDate, isNull);
          expect(entity.releasedByUserID, isNull);
          expect(entity.releasedByApplicationID, isNull);
        },
      );
    });

    group('Equatable', () {
      test('should be equal when two instances have identical properties', () {
        // Arrange
        final otherEntity = DetainLicensesEntity(
          detainLicenseID: 1,
          licenseID: 101,
          fineFees: 150.5,
          detainDate: tDetainDate,
          isReleased: 1,
          createdByUserID: 7,
          releaseDate: tReleaseDate,
          releasedByUserID: 9,
          releasedByApplicationID: 202,
        );

        // Assert
        expect(tFullEntity, equals(otherEntity));
        expect(tFullEntity.hashCode, equals(otherEntity.hashCode));
      });

      test(
        'should be equal when two instances have identical required properties and null optional properties',
        () {
          // Arrange
          final entity1 = DetainLicensesEntity(
            licenseID: 101,
            fineFees: 150.5,
            detainDate: tDetainDate,
            createdByUserID: 7,
          );
          final entity2 = DetainLicensesEntity(
            licenseID: 101,
            fineFees: 150.5,
            detainDate: tDetainDate,
            createdByUserID: 7,
          );

          // Assert
          expect(entity1, equals(entity2));
          expect(entity1.hashCode, equals(entity2.hashCode));
        },
      );

      test('should contain all properties in the exact expected order in props', () {
        // Assert
        expect(
          tFullEntity.props,
          equals([
            1,
            101,
            150.5,
            tDetainDate,
            1,
            7,
            tReleaseDate,
            9,
            202,
          ]),
        );
      });

      test('should not be equal when detainLicenseID differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: 2,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when licenseID differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: 999,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when fineFees differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: 200.0,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when detainDate differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: DateTime(2024, 5, 11),
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when isReleased differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: 0,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when createdByUserID differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: 8,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when releaseDate differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: DateTime(2024, 6, 2),
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when releasedByUserID differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: 10,
          releasedByApplicationID: tFullEntity.releasedByApplicationID,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });

      test('should not be equal when releasedByApplicationID differs', () {
        final modified = DetainLicensesEntity(
          detainLicenseID: tFullEntity.detainLicenseID,
          licenseID: tFullEntity.licenseID,
          fineFees: tFullEntity.fineFees,
          detainDate: tFullEntity.detainDate,
          isReleased: tFullEntity.isReleased,
          createdByUserID: tFullEntity.createdByUserID,
          releaseDate: tFullEntity.releaseDate,
          releasedByUserID: tFullEntity.releasedByUserID,
          releasedByApplicationID: 203,
        );

        expect(tFullEntity, isNot(equals(modified)));
      });
    });
  });
}
