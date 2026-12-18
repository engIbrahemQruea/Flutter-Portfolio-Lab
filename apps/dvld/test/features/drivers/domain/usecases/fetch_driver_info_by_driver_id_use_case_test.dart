import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:dvld/features/drivers/domain/repositories/drivers_repository.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_driver_info_by_driver_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDriversRepository extends Mock implements DriversRepository {}

void main() {
  late MockDriversRepository mockRepository;
  late FetchDriverInfoByDriverIdUseCase useCase;
  late DriversEntity tDriverEntity;
  const tDriverId = 5;

  setUp(() {
    mockRepository = MockDriversRepository();
    useCase = FetchDriverInfoByDriverIdUseCase(mockRepository);
    tDriverEntity = DriversEntity(
      driverID: tDriverId,
      personID: 10,
      createdByUserID: 1,
      createdDate: DateTime(2024, 1, 15, 10, 30),
    );
  });

  group('FetchDriverInfoByDriverIdUseCase', () {
    test(
      'should return Right(DriversEntity) when repository finds driver by driverId',
      () async {
        // Arrange
        when(
          () => mockRepository.fetchDriverInfoById(driverId: tDriverId),
        ).thenAnswer((_) async => Right(tDriverEntity));

        // Act
        final result = await useCase(tDriverId);

        // Assert
        expect(result, equals(Right<Failure, DriversEntity>(tDriverEntity)));
        verify(
          () => mockRepository.fetchDriverInfoById(driverId: tDriverId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should forward boundary driverId value to repository',
      () async {
        // Arrange
        const boundaryDriverId = 0;
        const tFailure = NotFoundFailure('Driver with ID 0 not found');
        when(
          () => mockRepository.fetchDriverInfoById(driverId: boundaryDriverId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(boundaryDriverId);

        // Assert
        expect(result, equals(const Left<Failure, DriversEntity>(tFailure)));
        verify(
          () => mockRepository.fetchDriverInfoById(driverId: boundaryDriverId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should preserve Left(NotFoundFailure) when driver is not found',
      () async {
        // Arrange
        const tFailure = NotFoundFailure('Driver not found');
        when(
          () => mockRepository.fetchDriverInfoById(driverId: tDriverId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tDriverId);

        // Assert
        expect(result, equals(const Left<Failure, DriversEntity>(tFailure)));
        verify(
          () => mockRepository.fetchDriverInfoById(driverId: tDriverId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should preserve Left(LocalDatabaseFailure) when repository fails',
      () async {
        // Arrange
        const tFailure = LocalDatabaseFailure('Database error');
        when(
          () => mockRepository.fetchDriverInfoById(driverId: tDriverId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tDriverId);

        // Assert
        expect(result, equals(const Left<Failure, DriversEntity>(tFailure)));
        verify(
          () => mockRepository.fetchDriverInfoById(driverId: tDriverId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
