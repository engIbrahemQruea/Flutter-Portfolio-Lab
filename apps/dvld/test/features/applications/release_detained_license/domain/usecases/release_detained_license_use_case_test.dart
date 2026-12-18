import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show
        LocalDatabaseFailure,
        NotFoundFailure,
        BusinessRuleFailure,
        UnexpectedFailure;
import 'package:dvld/features/applications/release_detained_license/domain/repositories/release_detained_license_repository.dart';
import 'package:dvld/features/applications/release_detained_license/domain/use_case/release_detained_license_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReleaseDetainedLicenseRepository extends Mock
    implements ReleaseDetainedLicenseRepository {}

void main() {
  group('ReleaseDetainedLicenseUseCase', () {
    late MockReleaseDetainedLicenseRepository mockRepository;
    late ReleaseDetainedLicenseUseCase useCase;

    setUpAll(() {
      registerFallbackValue(const (
        detainId: 0,
        releaseByUserId: 0,
        applicationTypeFees: 0.0,
      ));
    });

    setUp(() {
      mockRepository = MockReleaseDetainedLicenseRepository();
      useCase = ReleaseDetainedLicenseUseCase(mockRepository);
    });

    const tParams = (
      detainId: 1,
      releaseByUserId: 5,
      applicationTypeFees: 50.0,
    );

    const tResult = 100;

    test('returns Right(int) on success', () async {
      // Arrange
      when(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).thenAnswer((_) async => const Right(tResult));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result, equals(const Right(tResult)));
      verify(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns Left(Failure) when repository returns failure', () async {
      // Arrange
      const tFailure = LocalDatabaseFailure(
        'Failed to release detained license',
      );
      when(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).thenAnswer((_) async => const Left(tFailure));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result, equals(const Left(tFailure)));
      verify(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('passes correct parameters to repository', () async {
      // Arrange
      when(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).thenAnswer((_) async => const Right(tResult));

      // Act
      await useCase(tParams);

      // Assert
      verify(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).called(1);
    });

    test('calls repository exactly once', () async {
      // Arrange
      when(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).thenAnswer((_) async => const Right(tResult));

      // Act
      await useCase(tParams);

      // Assert
      verify(
        () => mockRepository.releaseDetainedLicense(params: tParams),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    group('with different parameter values', () {
      test('handles different detainId', () async {
        // Arrange
        const params = (
          detainId: 999,
          releaseByUserId: 10,
          applicationTypeFees: 75.0,
        );
        const result = 200;
        when(
          () => mockRepository.releaseDetainedLicense(params: params),
        ).thenAnswer((_) async => const Right(result));

        // Act
        final resultFuture = await useCase(params);

        // Assert
        expect(resultFuture, equals(const Right(result)));
        verify(
          () => mockRepository.releaseDetainedLicense(params: params),
        ).called(1);
      });

      test('handles zero application type fees', () async {
        // Arrange
        const params = (
          detainId: 2,
          releaseByUserId: 15,
          applicationTypeFees: 0.0,
        );
        const result = 201;
        when(
          () => mockRepository.releaseDetainedLicense(params: params),
        ).thenAnswer((_) async => const Right(result));

        // Act
        final resultFuture = await useCase(params);

        // Assert
        expect(resultFuture, equals(const Right(result)));
        verify(
          () => mockRepository.releaseDetainedLicense(params: params),
        ).called(1);
      });
    });

    group('failure types', () {
      test('returns LocalDatabaseFailure', () async {
        // Arrange
        const failure = LocalDatabaseFailure('Database error');
        when(
          () => mockRepository.releaseDetainedLicense(params: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });

      test('returns NotFoundFailure', () async {
        // Arrange
        const failure = NotFoundFailure('Detained license not found');
        when(
          () => mockRepository.releaseDetainedLicense(params: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });

      test('returns BusinessRuleFailure', () async {
        // Arrange
        const failure = BusinessRuleFailure('License already released');
        when(
          () => mockRepository.releaseDetainedLicense(params: tParams),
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
          () => mockRepository.releaseDetainedLicense(params: tParams),
        ).thenAnswer((_) async => const Left(failure));

        // Act
        final result = await useCase(tParams);

        // Assert
        expect(result, equals(const Left(failure)));
      });
    });
  });
}
