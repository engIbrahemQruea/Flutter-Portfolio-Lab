import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:dvld/features/drivers/domain/repositories/drivers_repository.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_all_drivers_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDriversRepository extends Mock implements DriversRepository {}

void main() {
  late MockDriversRepository mockRepository;
  late FetchAllDriversUseCase useCase;
  late List<DriversItemEntity> tDriversList;

  setUp(() {
    mockRepository = MockDriversRepository();
    useCase = FetchAllDriversUseCase(mockRepository);
    tDriversList = [
      DriversItemEntity(
        driverID: 1,
        personID: 10,
        nationalNo: 'N1234',
        fullName: 'Omar Hassan',
        createdDate: DateTime(2024, 1, 15),
        numberOfActiveLicenses: 2,
      ),
      DriversItemEntity(
        driverID: 2,
        personID: 20,
        nationalNo: 'N5678',
        fullName: 'Ali Ahmad',
        createdDate: DateTime(2024, 2, 20),
        numberOfActiveLicenses: 0,
      ),
    ];
  });

  group('FetchAllDriversUseCase', () {
    test(
      'should return Right(List<DriversItemEntity>) when repository succeeds',
      () async {
        // Arrange
        when(
          () => mockRepository.fetchAllDrivers(),
        ).thenAnswer((_) async => Right(tDriversList));

        // Act
        final result = await useCase();

        // Assert
        expect(
          result,
          equals(Right<Failure, List<DriversItemEntity>>(tDriversList)),
        );
        verify(() => mockRepository.fetchAllDrivers()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return Right(empty list) when repository returns no drivers',
      () async {
        // Arrange
        when(
          () => mockRepository.fetchAllDrivers(),
        ).thenAnswer((_) async => const Right([]));

        // Act
        final result = await useCase();

        // Assert
        expect(
          result,
          equals(const Right<Failure, List<DriversItemEntity>>([])),
        );
        verify(() => mockRepository.fetchAllDrivers()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should preserve Left(LocalDatabaseFailure) when repository fails',
      () async {
        // Arrange
        const tFailure = LocalDatabaseFailure('Failed to fetch drivers');
        when(
          () => mockRepository.fetchAllDrivers(),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase();

        // Assert
        expect(
          result,
          equals(const Left<Failure, List<DriversItemEntity>>(tFailure)),
        );
        verify(() => mockRepository.fetchAllDrivers()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
