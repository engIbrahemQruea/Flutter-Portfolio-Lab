import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_local_data_sources.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/detain_licenses_model.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/read_model/detain_license_item_model.dart';
import 'package:dvld/features/licenses/detain_licenses/data/repository_impl/detain_license_repository_impl.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_item_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_param.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDetainLicensesLocalDataSource extends Mock
    implements DetainLicensesLocalDataSource {}

class FakeDetainedLicensesModel extends Fake implements DetainedLicensesModel {}

void main() {
  late MockDetainLicensesLocalDataSource mockLocalDataSource;
  late DetainLicenseRepositoryImpl repository;

  late DateTime tDetainDate;
  late DateTime tReleaseDate;
  late DetainLicensesEntity tEntity;
  late DetainedLicensesModel tModel;
  late DetainLicenseParam tReleaseParam;

  setUpAll(() {
    registerFallbackValue(FakeDetainedLicensesModel());
  });

  setUp(() {
    mockLocalDataSource = MockDetainLicensesLocalDataSource();
    repository = DetainLicenseRepositoryImpl(mockLocalDataSource);

    tDetainDate = DateTime(2024, 5, 10, 14, 30);
    tReleaseDate = DateTime(2024, 6, 1, 9, 15);

    tEntity = DetainLicensesEntity(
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

    tModel = DetainedLicensesModel(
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

    tReleaseParam = (
      detainId: 12,
      releasedByUserId: 5,
      releaseApplicationID: 130,
      releaseDate: tReleaseDate,
    );
  });

  group('DetainLicenseRepositoryImpl', () {
    group('addNewDetainLicense', () {
      test(
        'should forward mapped model to local data source and return Right(id) on success',
        () async {
          // Arrange
          const tInsertedId = 15;
          when(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenAnswer((_) async => tInsertedId);

          // Act
          final result = await repository.addNewDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(result, equals(const Right<Failure, int>(tInsertedId)));
          final captured = verify(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: captureAny(named: 'detainLicensesModel'),
            ),
          ).captured.single as DetainedLicensesModel;
          expect(captured.detainLicenseID, equals(tEntity.detainLicenseID));
          expect(captured.licenseID, equals(tEntity.licenseID));
          expect(captured.fineFees, equals(tEntity.fineFees));
          expect(captured.detainDate, equals(tEntity.detainDate));
          expect(captured.isReleased, equals(tEntity.isReleased));
          expect(captured.createdByUserID, equals(tEntity.createdByUserID));
          expect(captured.releaseDate, equals(tEntity.releaseDate));
          expect(captured.releasedByUserID, equals(tEntity.releasedByUserID));
          expect(
            captured.releasedByApplicationID,
            equals(tEntity.releasedByApplicationID),
          );
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenThrow(const DatabaseQueryException('Insert failed'));

          // Act
          final result = await repository.addNewDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, int>(LocalDatabaseFailure('Insert failed'))),
          );
          verify(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LinkedRecordFailure) when ForeignKeyConstraintException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenThrow(const ForeignKeyConstraintException('Invalid LicenseID'));

          // Act
          final result = await repository.addNewDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, int>(LinkedRecordFailure('Invalid LicenseID')),
            ),
          );
          verify(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(DuplicateEntryFailure) when DuplicateRecordException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenThrow(const DuplicateRecordException('Duplicate detain ID'));

          // Act
          final result = await repository.addNewDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, int>(
                DuplicateEntryFailure('Duplicate detain ID'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(UnexpectedFailure) when an unexpected exception is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenThrow(Exception('Unexpected error'));

          // Act
          final result = await repository.addNewDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, int>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.addNewDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('getAllDetainLicenses', () {
      test(
        'should return Right(List<DetainLicenseItemEntity>) mapped from models on success',
        () async {
          // Arrange
          final tModels = [
            DetainLicenseItemModel(
              detainID: 12,
              licenseID: 27,
              detainDate: tDetainDate,
              isReleased: true,
              fineFees: 150.0,
              releaseDate: tReleaseDate,
              nationalNo: 'N1234',
              personID: 1,
              fullName: 'Omar Hassan',
              releaseApplicationID: 130,
            ),
            DetainLicenseItemModel(
              detainID: 14,
              licenseID: 28,
              detainDate: tDetainDate,
              isReleased: false,
              fineFees: 300.0,
              releaseDate: null,
              nationalNo: 'N5678',
              personID: 2,
              fullName: 'Ali Ahmad',
              releaseApplicationID: null,
            ),
          ];
          final expectedEntities =
              tModels.map((model) => model.mapToEntity()).toList();
          when(
            () => mockLocalDataSource.getAllDetainLicenses(),
          ).thenAnswer((_) async => tModels);

          // Act
          final result = await repository.getAllDetainLicenses();

          // Assert
          expect(result.isRight(), isTrue);
          result.fold(
            (_) => fail('Expected Right but got Left'),
            (entities) => expect(entities, equals(expectedEntities)),
          );
          verify(() => mockLocalDataSource.getAllDetainLicenses()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Right(empty list) when data source returns empty list',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getAllDetainLicenses(),
          ).thenAnswer((_) async => <DetainLicenseItemModel>[]);

          // Act
          final result = await repository.getAllDetainLicenses();

          // Assert
          expect(result.isRight(), isTrue);
          result.fold(
            (_) => fail('Expected Right but got Left'),
            (entities) => expect(entities, isEmpty),
          );
          verify(() => mockLocalDataSource.getAllDetainLicenses()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getAllDetainLicenses(),
          ).thenThrow(const DatabaseQueryException('Query failed'));

          // Act
          final result = await repository.getAllDetainLicenses();

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, List<DetainLicenseItemEntity>>(
                LocalDatabaseFailure('Query failed'),
              ),
            ),
          );
          verify(() => mockLocalDataSource.getAllDetainLicenses()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(UnexpectedFailure) when unexpected exception is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getAllDetainLicenses(),
          ).thenThrow(StateError('Corrupt state'));

          // Act
          final result = await repository.getAllDetainLicenses();

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, List<DetainLicenseItemEntity>>(
                UnexpectedFailure(),
              ),
            ),
          );
          verify(() => mockLocalDataSource.getAllDetainLicenses()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('getDetainLicenseInfoByDetainId', () {
      const tDetainId = 12;

      test(
        'should return Right(DetainLicensesEntity) when data source returns model',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getDetainLicenseInfoByDetainId(
              detainLicenseId: tDetainId,
            ),
          ).thenAnswer((_) async => tModel);

          // Act
          final result = await repository.getDetainLicenseInfoByDetainId(
            detainId: tDetainId,
          );

          // Assert
          expect(result, equals(Right<Failure, DetainLicensesEntity>(tEntity)));
          verify(
            () => mockLocalDataSource.getDetainLicenseInfoByDetainId(
              detainLicenseId: tDetainId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(NotFoundFailure) when RecordNotFoundException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getDetainLicenseInfoByDetainId(
              detainLicenseId: tDetainId,
            ),
          ).thenThrow(const RecordNotFoundException('Detain ID 12 not found'));

          // Act
          final result = await repository.getDetainLicenseInfoByDetainId(
            detainId: tDetainId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DetainLicensesEntity>(
                NotFoundFailure('Detain ID 12 not found'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.getDetainLicenseInfoByDetainId(
              detainLicenseId: tDetainId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getDetainLicenseInfoByDetainId(
              detainLicenseId: tDetainId,
            ),
          ).thenThrow(const DatabaseQueryException('DB error'));

          // Act
          final result = await repository.getDetainLicenseInfoByDetainId(
            detainId: tDetainId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DetainLicensesEntity>(
                LocalDatabaseFailure('DB error'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.getDetainLicenseInfoByDetainId(
              detainLicenseId: tDetainId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('getDetainLicenseInfoByLicenseId', () {
      const tLicenseId = 27;

      test(
        'should return Right(DetainLicensesEntity) when data source returns model',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => tModel);

          // Act
          final result = await repository.getDetainLicenseInfoByLicenseId(
            licenseId: tLicenseId,
          );

          // Assert
          expect(result, equals(Right<Failure, DetainLicensesEntity>(tEntity)));
          verify(
            () => mockLocalDataSource.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(NotFoundFailure) when RecordNotFoundException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenThrow(const RecordNotFoundException('License ID 27 not found'));

          // Act
          final result = await repository.getDetainLicenseInfoByLicenseId(
            licenseId: tLicenseId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DetainLicensesEntity>(
                NotFoundFailure('License ID 27 not found'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenThrow(const DatabaseQueryException('DB error'));

          // Act
          final result = await repository.getDetainLicenseInfoByLicenseId(
            licenseId: tLicenseId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DetainLicensesEntity>(
                LocalDatabaseFailure('DB error'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('isLicenseDetained', () {
      const tLicenseId = 27;

      test(
        'should return Right(true) when local data source returns true',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).thenAnswer((_) async => true);

          // Act
          final result = await repository.isLicenseDetained(
            licenseId: tLicenseId,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(true)));
          verify(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Right(false) when local data source returns false',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).thenAnswer((_) async => false);

          // Act
          final result = await repository.isLicenseDetained(
            licenseId: tLicenseId,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(false)));
          verify(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).thenThrow(const DatabaseQueryException('Query failed'));

          // Act
          final result = await repository.isLicenseDetained(
            licenseId: tLicenseId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, bool>(LocalDatabaseFailure('Query failed')),
            ),
          );
          verify(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(UnexpectedFailure) when unexpected exception is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).thenThrow(Exception('Unexpected'));

          // Act
          final result = await repository.isLicenseDetained(
            licenseId: tLicenseId,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, bool>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.isLicenseDetained(licenseId: tLicenseId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('releaseDetainLicense', () {
      test(
        'should forward detainLicenseParam and return Right(true) on success',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).thenAnswer((_) async => true);

          // Act
          final result = await repository.releaseDetainLicense(
            detainLicenseParam: tReleaseParam,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(true)));
          verify(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Right(false) when local data source returns false',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).thenAnswer((_) async => false);

          // Act
          final result = await repository.releaseDetainLicense(
            detainLicenseParam: tReleaseParam,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(false)));
          verify(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).thenThrow(const DatabaseQueryException('Release failed'));

          // Act
          final result = await repository.releaseDetainLicense(
            detainLicenseParam: tReleaseParam,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, bool>(
                LocalDatabaseFailure('Release failed'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LinkedRecordFailure) when ForeignKeyConstraintException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).thenThrow(const ForeignKeyConstraintException('FK violation'));

          // Act
          final result = await repository.releaseDetainLicense(
            detainLicenseParam: tReleaseParam,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, bool>(LinkedRecordFailure('FK violation')),
            ),
          );
          verify(
            () => mockLocalDataSource.releaseDetainLicense(
              detainLicenseParam: tReleaseParam,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('updateDetainLicense', () {
      test(
        'should forward mapped model and return Right(true) when update succeeds',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenAnswer((_) async => true);

          // Act
          final result = await repository.updateDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(true)));
          final captured = verify(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: captureAny(named: 'detainLicensesModel'),
            ),
          ).captured.single as DetainedLicensesModel;
          expect(captured.detainLicenseID, equals(tEntity.detainLicenseID));
          expect(captured.licenseID, equals(tEntity.licenseID));
          expect(captured.fineFees, equals(tEntity.fineFees));
          expect(captured.detainDate, equals(tEntity.detainDate));
          expect(captured.isReleased, equals(tEntity.isReleased));
          expect(captured.createdByUserID, equals(tEntity.createdByUserID));
          expect(captured.releaseDate, equals(tEntity.releaseDate));
          expect(captured.releasedByUserID, equals(tEntity.releasedByUserID));
          expect(
            captured.releasedByApplicationID,
            equals(tEntity.releasedByApplicationID),
          );
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Right(false) when local data source returns false',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenAnswer((_) async => false);

          // Act
          final result = await repository.updateDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(false)));
          verify(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenThrow(const DatabaseQueryException('Update failed'));

          // Act
          final result = await repository.updateDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, bool>(LocalDatabaseFailure('Update failed')),
            ),
          );
          verify(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(UnexpectedFailure) when unexpected exception is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).thenThrow(Exception('Unexpected'));

          // Act
          final result = await repository.updateDetainLicense(
            detainLicensesEntity: tEntity,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, bool>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.updateDetainLicense(
              detainLicensesModel: any(named: 'detainLicensesModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });
  });
}
