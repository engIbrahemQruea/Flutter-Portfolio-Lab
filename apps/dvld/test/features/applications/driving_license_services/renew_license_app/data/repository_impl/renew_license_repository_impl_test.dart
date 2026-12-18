import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show
        DatabaseQueryException,
        DuplicateRecordException,
        Failure,
        ForeignKeyConstraintException,
        LocalDatabaseFailure,
        LinkedRecordFailure,
        NotFoundFailure,
        RecordNotFoundException,
        UnexpectedFailure,
        DuplicateEntryFailure;
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/data/data_sources/renew_license_data_sources.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/data/repository_impl/renew_license_repository_impl.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/params/type_def.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/repositories/renew_license_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRenewLicenseDataSource extends Mock
    implements RenewLicenseDataSource {}

void main() {
  group('RenewLicenseRepositoryImpl', () {
    late MockRenewLicenseDataSource mockDataSource;
    late RenewLicenseRepositoryImpl repository;

    setUpAll(() {
      registerFallbackValue(
        const (
          oldLicenseId: 0,
          createdByUserId: 0,
          applicationFee: 0.0,
          notes: null,
        ),
      );
    });

    setUp(() {
      mockDataSource = MockRenewLicenseDataSource();
      repository = RenewLicenseRepositoryImpl(mockDataSource);
    });

    const RenewLicenseParam tParams = (
      oldLicenseId: 1,
      createdByUserId: 5,
      applicationFee: 50.0,
      notes: 'Renewal notes',
    );

    const RenewLicenseResult tResult = (
      applicationId: 100,
      newLicenseId: 200,
    );

    group('createRenewLicense', () {
      test('returns Right(RenewLicenseResult) when data source succeeds',
          () async {
        // Arrange
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenAnswer((_) async => tResult);

        // Act
        final result = await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        expect(result, equals(const Right(tResult)));
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('returns Left(NotFoundFailure) when data source throws RecordNotFoundException',
          () async {
        // Arrange
        const exception = RecordNotFoundException('License not found.');
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenThrow(exception);

        // Act
        final result = await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) {
            expect(failure, isA<NotFoundFailure>());
            expect(failure.message, equals('License not found.'));
          },
          (_) => fail('Expected Left but got Right'),
        );
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
      });

      test('returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException',
          () async {
        // Arrange
        const exception = DatabaseQueryException('The old license is not active.');
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenThrow(exception);

        // Act
        final result = await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(failure.message, equals('The old license is not active.'));
          },
          (_) => fail('Expected Left but got Right'),
        );
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
      });

      test(
          'returns Left(DuplicateEntryFailure) when data source throws DuplicateRecordException',
          () async {
        // Arrange
        const exception = DuplicateRecordException(
          'Record already exists and violates a unique constraint.',
        );
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenThrow(exception);

        // Act
        final result = await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) {
            expect(failure, isA<DuplicateEntryFailure>());
            expect(
              failure.message,
              equals(
                'Record already exists and violates a unique constraint.',
              ),
            );
          },
          (_) => fail('Expected Left but got Right'),
        );
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
      });

      test(
          'returns Left(LinkedRecordFailure) when data source throws ForeignKeyConstraintException',
          () async {
        // Arrange
        const exception = ForeignKeyConstraintException(
          'Cannot complete operation because linked records exist.',
        );
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenThrow(exception);

        // Act
        final result = await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) {
            expect(failure, isA<LinkedRecordFailure>());
            expect(
              failure.message,
              equals(
                'Cannot complete operation because linked records exist.',
              ),
            );
          },
          (_) => fail('Expected Left but got Right'),
        );
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
      });

      test('returns Left(UnexpectedFailure) when data source throws unexpected error',
          () async {
        // Arrange
        final exception = Exception('Some unexpected error');
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenThrow(exception);

        // Act
        final result = await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) {
            expect(failure, isA<UnexpectedFailure>());
          },
          (_) => fail('Expected Left but got Right'),
        );
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
      });

      test('forwards all parameters correctly to data source', () async {
        // Arrange
        const params = (
          oldLicenseId: 999,
          createdByUserId: 42,
          applicationFee: 123.45,
          notes: 'Test notes',
        );
        const result = (
          applicationId: 1000,
          newLicenseId: 2000,
        );
        when(() => mockDataSource.createRenewLicense(licenseParam: params))
            .thenAnswer((_) async => result);

        // Act
        await repository.createRenewLicense(licenseParam: params);

        // Assert
        verify(() => mockDataSource.createRenewLicense(licenseParam: params))
            .called(1);
      });

      test('handles null notes parameter', () async {
        // Arrange
        const params = (
          oldLicenseId: 2,
          createdByUserId: 10,
          applicationFee: 75.0,
          notes: null,
        );
        const result = (
          applicationId: 101,
          newLicenseId: 201,
        );
        when(() => mockDataSource.createRenewLicense(licenseParam: params))
            .thenAnswer((_) async => result);

        // Act
        final resultFuture = await repository.createRenewLicense(licenseParam: params);

        // Assert
        expect(resultFuture, equals(const Right(result)));
        verify(() => mockDataSource.createRenewLicense(licenseParam: params))
            .called(1);
      });

      test('handles zero application fee', () async {
        // Arrange
        const params = (
          oldLicenseId: 3,
          createdByUserId: 15,
          applicationFee: 0.0,
          notes: 'Free renewal',
        );
        const result = (
          applicationId: 102,
          newLicenseId: 202,
        );
        when(() => mockDataSource.createRenewLicense(licenseParam: params))
            .thenAnswer((_) async => result);

        // Act
        final resultFuture = await repository.createRenewLicense(licenseParam: params);

        // Assert
        expect(resultFuture, equals(const Right(result)));
        verify(() => mockDataSource.createRenewLicense(licenseParam: params))
            .called(1);
      });

      test('calls data source exactly once', () async {
        // Arrange
        when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .thenAnswer((_) async => tResult);

        // Act
        await repository.createRenewLicense(licenseParam: tParams);

        // Assert
        verify(() => mockDataSource.createRenewLicense(licenseParam: tParams))
            .called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      group('specific DatabaseQueryException messages from data source', () {
        test('maps "License not found" to NotFoundFailure', () async {
          // Arrange
          const exception = RecordNotFoundException('License not found.');
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "License class not found" to NotFoundFailure', () async {
          // Arrange
          const exception = RecordNotFoundException('License class not found.');
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "Driver not found" to NotFoundFailure', () async {
          // Arrange
          const exception = RecordNotFoundException('Driver not found.');
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "The old license is not active" to LocalDatabaseFailure', () async {
          // Arrange
          const exception = DatabaseQueryException('The old license is not active.');
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<LocalDatabaseFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "The old license has not expired yet" to LocalDatabaseFailure', () async {
          // Arrange
          const exception =
              DatabaseQueryException('The old license has not expired yet.');
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<LocalDatabaseFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "The driver does not have a valid person ID" to LocalDatabaseFailure',
            () async {
          // Arrange
          const exception = DatabaseQueryException(
            'The driver does not have a valid person ID.',
          );
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<LocalDatabaseFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "Failed to create renewal application" to LocalDatabaseFailure',
            () async {
          // Arrange
          const exception = DatabaseQueryException(
            'Failed to create renewal application.',
          );
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<LocalDatabaseFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "Failed to create the renewed license" to LocalDatabaseFailure',
            () async {
          // Arrange
          const exception = DatabaseQueryException(
            'Failed to create the renewed license.',
          );
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<LocalDatabaseFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "The old license could not be deactivated" to LocalDatabaseFailure',
            () async {
          // Arrange
          const exception = DatabaseQueryException(
            'The old license could not be deactivated.',
          );
          when(() => mockDataSource.createRenewLicense(licenseParam: tParams))
              .thenThrow(exception);

          // Act
          final result = await repository.createRenewLicense(licenseParam: tParams);

          // Assert
          result.fold(
            (failure) => expect(failure, isA<LocalDatabaseFailure>()),
            (_) => fail('Expected Left'),
          );
        });
      });
    });
  });
}