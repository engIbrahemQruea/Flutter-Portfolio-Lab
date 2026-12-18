import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/data/data_sources/drivers_local_data_source.dart';
import 'package:dvld/features/drivers/data/models/driver_model.dart';
import 'package:dvld/features/drivers/data/models/read_model/drivers_item_model.dart';
import 'package:dvld/features/drivers/data/repository_impl/drivers_repository_impl.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDriversLocalDataSource extends Mock
    implements DriversLocalDataSource {}

void main() {
  late MockDriversLocalDataSource mockLocalDataSource;
  late DriversRepositoryImpl repository;

  late DateTime tCreatedDate;
  late DriversEntity tDriverEntity;
  late DriversEntity tNewDriverEntity;
  late DriverModel tDriverModel;

  setUpAll(() {
    registerFallbackValue(
      DriverModel(
        driverID: 0,
        personID: 0,
        createdByUserID: 0,
        createdDate: DateTime(2024),
      ),
    );
  });

  setUp(() {
    mockLocalDataSource = MockDriversLocalDataSource();
    repository = DriversRepositoryImpl(mockLocalDataSource);

    tCreatedDate = DateTime(2024, 3, 15, 11, 30);

    tDriverEntity = DriversEntity(
      driverID: 5,
      personID: 10,
      createdByUserID: 1,
      createdDate: tCreatedDate,
    );

    tNewDriverEntity = DriversEntity(
      driverID: null,
      personID: 10,
      createdByUserID: 1,
      createdDate: tCreatedDate,
    );

    tDriverModel = DriverModel(
      driverID: 5,
      personID: 10,
      createdByUserID: 1,
      createdDate: tCreatedDate,
    );
  });

  group('DriversRepositoryImpl', () {
    group('addNewDriver', () {
      test(
        'should forward mapped DriverModel with null driverID and return Right(id) on success',
        () async {
          // Arrange
          const tInsertedId = 8;
          when(
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenAnswer((_) async => tInsertedId);

          // Act
          final result = await repository.addNewDriver(
            driverEntity: tNewDriverEntity,
          );

          // Assert
          expect(result, equals(const Right<Failure, int>(tInsertedId)));
          final captured = verify(
            () => mockLocalDataSource.addNewDriver(
              driverModel: captureAny(named: 'driverModel'),
            ),
          ).captured.single as DriverModel;
          expect(captured.driverID, isNull);
          expect(captured.personID, equals(tNewDriverEntity.personID));
          expect(
            captured.createdByUserID,
            equals(tNewDriverEntity.createdByUserID),
          );
          expect(captured.createdDate, equals(tNewDriverEntity.createdDate));
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(const DatabaseQueryException('Insert failed'));

          // Act
          final result = await repository.addNewDriver(
            driverEntity: tNewDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, int>(LocalDatabaseFailure('Insert failed')),
            ),
          );
          verify(
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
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
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(const ForeignKeyConstraintException('Invalid PersonID'));

          // Act
          final result = await repository.addNewDriver(
            driverEntity: tNewDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, int>(LinkedRecordFailure('Invalid PersonID')),
            ),
          );
          verify(
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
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
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(const DuplicateRecordException('Driver already exists'));

          // Act
          final result = await repository.addNewDriver(
            driverEntity: tNewDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, int>(
                DuplicateEntryFailure('Driver already exists'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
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
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(Exception('Unexpected'));

          // Act
          final result = await repository.addNewDriver(
            driverEntity: tNewDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, int>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.addNewDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('fetchAllDrivers', () {
      test(
        'should return Right(List<DriversItemEntity>) mapped from models on success',
        () async {
          // Arrange
          final tModels = [
            DriversItemModel(
              driverID: 1,
              personID: 10,
              nationalNo: 'N1234',
              fullName: 'Omar Hassan',
              createdDate: tCreatedDate,
              numberOfActiveLicenses: 2,
            ),
            DriversItemModel(
              driverID: 2,
              personID: 20,
              nationalNo: 'N5678',
              fullName: 'Ali Ahmad',
              createdDate: tCreatedDate,
              numberOfActiveLicenses: 0,
            ),
          ];
          final expectedEntities =
              tModels.map((model) => model.mapToEntity()).toList();
          when(
            () => mockLocalDataSource.fetchAllDrivers(),
          ).thenAnswer((_) async => tModels);

          // Act
          final result = await repository.fetchAllDrivers();

          // Assert
          expect(result.isRight(), isTrue);
          result.fold(
            (_) => fail('Expected Right but got Left'),
            (entities) => expect(entities, equals(expectedEntities)),
          );
          verify(() => mockLocalDataSource.fetchAllDrivers()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Right(empty list) when data source returns empty list',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchAllDrivers(),
          ).thenAnswer((_) async => <DriversItemModel>[]);

          // Act
          final result = await repository.fetchAllDrivers();

          // Assert
          expect(result.isRight(), isTrue);
          result.fold(
            (_) => fail('Expected Right but got Left'),
            (entities) => expect(entities, isEmpty),
          );
          verify(() => mockLocalDataSource.fetchAllDrivers()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchAllDrivers(),
          ).thenThrow(const DatabaseQueryException('Query failed'));

          // Act
          final result = await repository.fetchAllDrivers();

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, List<DriversItemEntity>>(
                LocalDatabaseFailure('Query failed'),
              ),
            ),
          );
          verify(() => mockLocalDataSource.fetchAllDrivers()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(UnexpectedFailure) when unexpected exception is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchAllDrivers(),
          ).thenThrow(StateError('Corrupt state'));

          // Act
          final result = await repository.fetchAllDrivers();

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, List<DriversItemEntity>>(UnexpectedFailure()),
            ),
          );
          verify(() => mockLocalDataSource.fetchAllDrivers()).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('fetchDriverInfoById', () {
      const tDriverId = 5;

      test(
        'should forward driverId and return Right(DriversEntity) on success',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).thenAnswer((_) async => tDriverModel);

          // Act
          final result = await repository.fetchDriverInfoById(
            driverId: tDriverId,
          );

          // Assert
          expect(result, equals(Right<Failure, DriversEntity>(tDriverEntity)));
          verify(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(NotFoundFailure) when RecordNotFoundException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).thenThrow(
            const RecordNotFoundException('Driver not found with ID: 5'),
          );

          // Act
          final result = await repository.fetchDriverInfoById(
            driverId: tDriverId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DriversEntity>(
                NotFoundFailure('Driver not found with ID: 5'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(LocalDatabaseFailure) when DatabaseQueryException is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).thenThrow(const DatabaseQueryException('DB error'));

          // Act
          final result = await repository.fetchDriverInfoById(
            driverId: tDriverId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DriversEntity>(
                LocalDatabaseFailure('DB error'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Left(UnexpectedFailure) when unexpected exception is thrown',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).thenThrow(Exception('Unexpected'));

          // Act
          final result = await repository.fetchDriverInfoById(
            driverId: tDriverId,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, DriversEntity>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.fetchDriverInfoById(driverId: tDriverId),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('fetchDriverInfoByPersonId', () {
      const tPersonId = 10;

      test(
        'should forward personId and return Right(DriversEntity) on success',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
            ),
          ).thenAnswer((_) async => tDriverModel);

          // Act
          final result = await repository.fetchDriverInfoByPersonId(
            personId: tPersonId,
          );

          // Assert
          expect(result, equals(Right<Failure, DriversEntity>(tDriverEntity)));
          verify(
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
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
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
            ),
          ).thenThrow(
            const RecordNotFoundException('Driver not found with Person ID: 10'),
          );

          // Act
          final result = await repository.fetchDriverInfoByPersonId(
            personId: tPersonId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DriversEntity>(
                NotFoundFailure('Driver not found with Person ID: 10'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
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
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
            ),
          ).thenThrow(const DatabaseQueryException('DB error'));

          // Act
          final result = await repository.fetchDriverInfoByPersonId(
            personId: tPersonId,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, DriversEntity>(
                LocalDatabaseFailure('DB error'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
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
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
            ),
          ).thenThrow(Exception('Unexpected'));

          // Act
          final result = await repository.fetchDriverInfoByPersonId(
            personId: tPersonId,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, DriversEntity>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.fetchDriverInfoByPersonId(
              personId: tPersonId,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });

    group('updateDriver', () {
      test(
        'should forward mapped DriverModel and return Right(true) when update succeeds',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenAnswer((_) async => true);

          // Act
          final result = await repository.updateDriver(
            driverEntity: tDriverEntity,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(true)));
          final captured = verify(
            () => mockLocalDataSource.updateDriver(
              driverModel: captureAny(named: 'driverModel'),
            ),
          ).captured.single as DriverModel;
          expect(captured.driverID, equals(tDriverEntity.driverID));
          expect(captured.personID, equals(tDriverEntity.personID));
          expect(
            captured.createdByUserID,
            equals(tDriverEntity.createdByUserID),
          );
          expect(captured.createdDate, equals(tDriverEntity.createdDate));
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );

      test(
        'should return Right(false) when data source updates zero rows',
        () async {
          // Arrange
          when(
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenAnswer((_) async => false);

          // Act
          final result = await repository.updateDriver(
            driverEntity: tDriverEntity,
          );

          // Assert
          expect(result, equals(const Right<Failure, bool>(false)));
          verify(
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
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
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(
            const DatabaseQueryException('Cannot update driver without driverID.'),
          );

          // Act
          final result = await repository.updateDriver(
            driverEntity: tNewDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, bool>(
                LocalDatabaseFailure('Cannot update driver without driverID.'),
              ),
            ),
          );
          verify(
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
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
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(const ForeignKeyConstraintException('FK constraint'));

          // Act
          final result = await repository.updateDriver(
            driverEntity: tDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(
              const Left<Failure, bool>(LinkedRecordFailure('FK constraint')),
            ),
          );
          verify(
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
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
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).thenThrow(Exception('Unexpected'));

          // Act
          final result = await repository.updateDriver(
            driverEntity: tDriverEntity,
          );

          // Assert
          expect(
            result,
            equals(const Left<Failure, bool>(UnexpectedFailure())),
          );
          verify(
            () => mockLocalDataSource.updateDriver(
              driverModel: any(named: 'driverModel'),
            ),
          ).called(1);
          verifyNoMoreInteractions(mockLocalDataSource);
        },
      );
    });
  });
}
