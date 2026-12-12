import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_item_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/get_all_detain_licenses_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

void main() {
  late MockDetainLicensesRepository mockRepository;
  late GetAllDetainLicensesUseCase useCase;
  late List<DetainLicenseItemEntity> tDetainLicensesList;

  setUp(() {
    mockRepository = MockDetainLicensesRepository();
    useCase = GetAllDetainLicensesUseCase(mockRepository);
    tDetainLicensesList = [
      DetainLicenseItemEntity(
        detainID: 12,
        licenseID: 27,
        detainDate: DateTime(2023, 10, 10, 9, 17),
        isReleased: true,
        fineFees: 150.0,
        releaseDate: DateTime(2023, 10, 10, 9, 20),
        nationalNo: 'N1234',
        personID: 1,
        fullName: 'Omar Hassan',
        releaseApplicationID: 130,
      ),
      DetainLicenseItemEntity(
        detainID: 14,
        licenseID: 28,
        detainDate: DateTime(2023, 10, 10, 9, 23),
        isReleased: false,
        fineFees: 300.0,
        releaseDate: null,
        nationalNo: 'N5678',
        personID: 2,
        fullName: 'Ali Ahmad',
        releaseApplicationID: null,
      ),
    ];
  });

  group('GetAllDetainLicensesUseCase', () {
    test(
      'should return Right(List<DetainLicenseItemEntity>) when repository succeeds',
      () async {
        // Arrange
        when(
          () => mockRepository.getAllDetainLicenses(),
        ).thenAnswer((_) async => Right(tDetainLicensesList));

        // Act
        final result = await useCase();

        // Assert
        expect(
          result,
          equals(Right<Failure, List<DetainLicenseItemEntity>>(tDetainLicensesList)),
        );
        verify(() => mockRepository.getAllDetainLicenses()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return Right(empty list) when repository returns no detain licenses',
      () async {
        // Arrange
        when(
          () => mockRepository.getAllDetainLicenses(),
        ).thenAnswer((_) async => const Right([]));

        // Act
        final result = await useCase();

        // Assert
        expect(
          result,
          equals(const Right<Failure, List<DetainLicenseItemEntity>>([])),
        );
        verify(() => mockRepository.getAllDetainLicenses()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return Left(LocalDatabaseFailure) when repository fails',
      () async {
        // Arrange
        const tFailure = LocalDatabaseFailure('Database query failed');
        when(
          () => mockRepository.getAllDetainLicenses(),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase();

        // Assert
        expect(
          result,
          equals(const Left<Failure, List<DetainLicenseItemEntity>>(tFailure)),
        );
        verify(() => mockRepository.getAllDetainLicenses()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
