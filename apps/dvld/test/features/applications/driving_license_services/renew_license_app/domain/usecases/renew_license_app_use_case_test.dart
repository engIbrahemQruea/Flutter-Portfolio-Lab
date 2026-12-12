import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show
        LocalDatabaseFailure,
        NotFoundFailure,
        BusinessRuleFailure,
        UnexpectedFailure;
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/params/type_def.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/repositories/renew_license_repository.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/use_case/renew_license_app_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRenewLicenseRepository extends Mock
    implements RenewLicenseRepository {}

void main() {
  group('RenewLicenseAppUseCase', () {
    late MockRenewLicenseRepository mockRepository;
    late RenewLicenseAppUseCase useCase;

    const RenewLicenseParam tParams = (
      oldLicenseId: 1,
      createdByUserId: 5,
      applicationFee: 50.0,
      notes: 'Renewal notes',
    );

    const RenewLicenseResult tResult = (applicationId: 100, newLicenseId: 200);

    const RenewLicenseParam paramsWithNullNotes = (
      oldLicenseId: 2,
      createdByUserId: 10,
      applicationFee: 75.0,
      notes: null,
    );

    const RenewLicenseResult resultWithNullNotes = (
      applicationId: 101,
      newLicenseId: 201,
    );

    const RenewLicenseParam paramsZeroFee = (
      oldLicenseId: 3,
      createdByUserId: 15,
      applicationFee: 0.0,
      notes: 'Free renewal',
    );

    const RenewLicenseResult resultZeroFee = (
      applicationId: 102,
      newLicenseId: 202,
    );

    setUpAll(() {
      registerFallbackValue(const (
        oldLicenseId: 0,
        createdByUserId: 0,
        applicationFee: 0.0,
        notes: null,
      ));
    });

    setUp(() {
      mockRepository = MockRenewLicenseRepository();
      useCase = RenewLicenseAppUseCase(mockRepository);
    });

    test('returns Right(RenewLicenseResult) on success', () async {
      // Arrange
      when(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).thenAnswer((_) async => const Right(tResult));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result, equals(const Right(tResult)));
      verify(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns Left(Failure) when repository returns failure', () async {
      // Arrange
      const tFailure = LocalDatabaseFailure('Failed to renew license');
      when(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).thenAnswer((_) async => const Left(tFailure));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result, equals(const Left(tFailure)));
      verify(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('passes correct parameters to repository', () async {
      // Arrange
      when(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).thenAnswer((_) async => const Right(tResult));

      // Act
      await useCase(tParams);

      // Assert
      verify(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).called(1);
    });

    test('calls repository exactly once', () async {
      // Arrange
      when(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).thenAnswer((_) async => const Right(tResult));

      // Act
      await useCase(tParams);

      // Assert
      verify(
        () => mockRepository.createRenewLicense(licenseParam: tParams),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    group('with different parameter values', () {
      test('handles null notes parameter', () async {
        // Arrange
        when(
          () => mockRepository.createRenewLicense(
            licenseParam: paramsWithNullNotes,
          ),
        ).thenAnswer((_) async => const Right(resultWithNullNotes));

        // Act
        final result = await useCase(paramsWithNullNotes);

        // Assert
        expect(result, equals(const Right(resultWithNullNotes)));
        verify(
          () => mockRepository.createRenewLicense(
            licenseParam: paramsWithNullNotes,
          ),
        ).called(1);
      });

      test('handles zero application fee', () async {
        // Arrange
        when(
          () => mockRepository.createRenewLicense(licenseParam: paramsZeroFee),
        ).thenAnswer((_) async => const Right(resultZeroFee));

        // Act
        final result = await useCase(paramsZeroFee);

        // Assert
        expect(result, equals(const Right(resultZeroFee)));
        verify(
          () => mockRepository.createRenewLicense(licenseParam: paramsZeroFee),
        ).called(1);
      });
    });

    group('failure types', () {
      test('returns LocalDatabaseFailure', () async {
        // Arrange
        const failure = LocalDatabaseFailure('Database error');
        when(
          () => mockRepository.createRenewLicense(licenseParam: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });

      test('returns NotFoundFailure', () async {
        // Arrange
        const failure = NotFoundFailure('License not found');
        when(
          () => mockRepository.createRenewLicense(licenseParam: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });

      test('returns BusinessRuleFailure', () async {
        // Arrange
        const failure = BusinessRuleFailure('License not expired yet');
        when(
          () => mockRepository.createRenewLicense(licenseParam: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });

      test('returns UnexpectedFailure', () async {
        // Arrange
        const failure = UnexpectedFailure('Unexpected error');
        when(
          () => mockRepository.createRenewLicense(licenseParam: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });
    });
  });
}
