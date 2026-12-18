import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/add_detain_license_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

void main() {
  late MockDetainLicensesRepository mockRepository;
  late AddDetainLicenseUseCase useCase;
  late DetainLicensesEntity tDetainEntity;

  setUp(() {
    mockRepository = MockDetainLicensesRepository();
    useCase = AddDetainLicenseUseCase(mockRepository);
    tDetainEntity = DetainLicensesEntity(
      licenseID: 27,
      fineFees: 150.0,
      detainDate: DateTime(2024, 5, 10, 14, 30),
      createdByUserID: 1,
    );
  });

  group('AddDetainLicenseUseCase', () {
    test(
      'should return Right(detainId) when repository adds detain license successfully',
      () async {
        // Arrange
        const tCreatedDetainId = 15;
        when(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: tDetainEntity,
          ),
        ).thenAnswer((_) async => const Right(tCreatedDetainId));

        // Act
        final result = await useCase(tDetainEntity);

        // Assert
        expect(result, equals(const Right<Failure, int>(tCreatedDetainId)));
        verify(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: tDetainEntity,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should forward entity with all optional fields populated to repository',
      () async {
        // Arrange
        final fullEntity = DetainLicensesEntity(
          detainLicenseID: 15,
          licenseID: 27,
          fineFees: 250.5,
          detainDate: DateTime(2024, 5, 10, 14, 30),
          isReleased: 0,
          createdByUserID: 1,
          releaseDate: DateTime(2024, 6, 1, 9, 0),
          releasedByUserID: 2,
          releasedByApplicationID: 130,
        );
        when(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: fullEntity,
          ),
        ).thenAnswer((_) async => const Right(15));

        // Act
        final result = await useCase(fullEntity);

        // Assert
        expect(result, equals(const Right<Failure, int>(15)));
        verify(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: fullEntity,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return Left(LocalDatabaseFailure) when repository fails to add detain license',
      () async {
        // Arrange
        const tFailure = LocalDatabaseFailure('Failed to insert detain record');
        when(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: tDetainEntity,
          ),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tDetainEntity);

        // Assert
        expect(result, equals(const Left<Failure, int>(tFailure)));
        verify(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: tDetainEntity,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should preserve Left(BusinessRuleFailure) returned by repository',
      () async {
        // Arrange
        const tFailure = BusinessRuleFailure('License is already detained');
        when(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: tDetainEntity,
          ),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tDetainEntity);

        // Assert
        expect(result, equals(const Left<Failure, int>(tFailure)));
        verify(
          () => mockRepository.addNewDetainLicense(
            detainLicensesEntity: tDetainEntity,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
