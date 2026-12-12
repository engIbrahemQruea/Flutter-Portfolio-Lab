import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:dvld/features/drivers/domain/repositories/drivers_repository.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_driver_info_by_person_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDriversRepository extends Mock implements DriversRepository {}

void main() {
  late MockDriversRepository mockRepository;
  late FetchDriverInfoByPersonIdUseCase useCase;
  late DriversEntity tDriverEntity;
  const tPersonId = 10;

  setUp(() {
    mockRepository = MockDriversRepository();
    useCase = FetchDriverInfoByPersonIdUseCase(mockRepository);
    tDriverEntity = DriversEntity(
      driverID: 5,
      personID: tPersonId,
      createdByUserID: 1,
      createdDate: DateTime(2024, 1, 15, 10, 30),
    );
  });

  group('FetchDriverInfoByPersonIdUseCase', () {
    test(
      'should return Right(DriversEntity) when repository finds driver by personId',
      () async {
        // Arrange
        when(
          () => mockRepository.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));

        // Act
        final result = await useCase(tPersonId);

        // Assert
        expect(result, equals(Right<Failure, DriversEntity>(tDriverEntity)));
        verify(
          () => mockRepository.fetchDriverInfoByPersonId(personId: tPersonId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should forward boundary personId value to repository',
      () async {
        // Arrange
        const boundaryPersonId = 0;
        const tFailure = NotFoundFailure('Driver for person 0 not found');
        when(
          () => mockRepository.fetchDriverInfoByPersonId(
            personId: boundaryPersonId,
          ),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(boundaryPersonId);

        // Assert
        expect(result, equals(const Left<Failure, DriversEntity>(tFailure)));
        verify(
          () => mockRepository.fetchDriverInfoByPersonId(
            personId: boundaryPersonId,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should preserve Left(NotFoundFailure) when driver is not found for personId',
      () async {
        // Arrange
        const tFailure = NotFoundFailure('Driver not found');
        when(
          () => mockRepository.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tPersonId);

        // Assert
        expect(result, equals(const Left<Failure, DriversEntity>(tFailure)));
        verify(
          () => mockRepository.fetchDriverInfoByPersonId(personId: tPersonId),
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
          () => mockRepository.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tPersonId);

        // Assert
        expect(result, equals(const Left<Failure, DriversEntity>(tFailure)));
        verify(
          () => mockRepository.fetchDriverInfoByPersonId(personId: tPersonId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
