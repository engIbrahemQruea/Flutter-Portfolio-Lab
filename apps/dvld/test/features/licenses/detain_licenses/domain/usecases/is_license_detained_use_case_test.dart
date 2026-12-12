import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

void main() {
  late MockDetainLicensesRepository mockRepository;
  late IsLicenseDetainedUseCase useCase;
  const tLicenseId = 27;

  setUp(() {
    mockRepository = MockDetainLicensesRepository();
    useCase = IsLicenseDetainedUseCase(mockRepository);
  });

  group('IsLicenseDetainedUseCase', () {
    test(
      'should return Right(true) when repository reports license is detained',
      () async {
        // Arrange
        when(
          () => mockRepository.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(true));

        // Act
        final result = await useCase(tLicenseId);

        // Assert
        expect(result, equals(const Right<Failure, bool>(true)));
        verify(
          () => mockRepository.isLicenseDetained(licenseId: tLicenseId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return Right(false) when repository reports license is not detained',
      () async {
        // Arrange
        when(
          () => mockRepository.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        // Act
        final result = await useCase(tLicenseId);

        // Assert
        expect(result, equals(const Right<Failure, bool>(false)));
        verify(
          () => mockRepository.isLicenseDetained(licenseId: tLicenseId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should forward boundary licenseId value to repository',
      () async {
        // Arrange
        const boundaryLicenseId = 0;
        when(
          () => mockRepository.isLicenseDetained(licenseId: boundaryLicenseId),
        ).thenAnswer((_) async => const Right(false));

        // Act
        final result = await useCase(boundaryLicenseId);

        // Assert
        expect(result, equals(const Right<Failure, bool>(false)));
        verify(
          () => mockRepository.isLicenseDetained(licenseId: boundaryLicenseId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return Left(LocalDatabaseFailure) when repository fails',
      () async {
        // Arrange
        const tFailure = LocalDatabaseFailure('Failed to check detain status');
        when(
          () => mockRepository.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Act
        final result = await useCase(tLicenseId);

        // Assert
        expect(result, equals(const Left<Failure, bool>(tFailure)));
        verify(
          () => mockRepository.isLicenseDetained(licenseId: tLicenseId),
        ).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
