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
import 'package:dvld/features/applications/release_detained_license/data/data_sources/release_detained_license_data_source.dart';
import 'package:dvld/features/applications/release_detained_license/data/repositories/release_detained_license_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReleaseDetainedLicenseDataSource extends Mock
    implements ReleaseDetainedLicenseDataSource {}

void main() {
  group('ReleaseDetainedLicenseRepositoryImpl', () {
    late MockReleaseDetainedLicenseDataSource mockDataSource;
    late ReleaseDetainedLicenseRepositoryImpl repository;

    setUpAll(() {
      registerFallbackValue(const (
        detainId: 0,
        releaseByUserId: 0,
        applicationTypeFees: 0.0,
      ));
    });

    setUp(() {
      mockDataSource = MockReleaseDetainedLicenseDataSource();
      repository = ReleaseDetainedLicenseRepositoryImpl(mockDataSource);
    });

    const tParams = (
      detainId: 1,
      releaseByUserId: 5,
      applicationTypeFees: 50.0,
    );

    const tResult = 100;

    group('releaseDetainedLicense', () {
      test('returns Right(int) when data source succeeds', () async {
        // Arrange
        when(
          () => mockDataSource.releaseDetainLicense(param: tParams),
        ).thenAnswer((_) async => tResult);

        // Act
        final result = await repository.releaseDetainedLicense(params: tParams);

        // Assert
        expect(result, equals(const Right(tResult)));
        verify(
          () => mockDataSource.releaseDetainLicense(param: tParams),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test(
        'returns Left(NotFoundFailure) when data source throws RecordNotFoundException',
        () async {
          // Arrange
          const exception = RecordNotFoundException('Detain record not found.');
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold((failure) {
            expect(failure, isA<NotFoundFailure>());
            expect(failure.message, equals('Detain record not found.'));
          }, (_) => fail('Expected Left but got Right'));
          verify(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).called(1);
        },
      );

      test(
        'returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException',
        () async {
          // Arrange
          const exception = DatabaseQueryException(
            'This license has already been released.',
          );
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold((failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(
              failure.message,
              equals('This license has already been released.'),
            );
          }, (_) => fail('Expected Left but got Right'));
          verify(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).called(1);
        },
      );

      test(
        'returns Left(DuplicateEntryFailure) when data source throws DuplicateRecordException',
        () async {
          // Arrange
          const exception = DuplicateRecordException(
            'Record already exists and violates a unique constraint.',
          );
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold((failure) {
            expect(failure, isA<DuplicateEntryFailure>());
            expect(
              failure.message,
              equals('Record already exists and violates a unique constraint.'),
            );
          }, (_) => fail('Expected Left but got Right'));
          verify(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).called(1);
        },
      );

      test(
        'returns Left(LinkedRecordFailure) when data source throws ForeignKeyConstraintException',
        () async {
          // Arrange
          const exception = ForeignKeyConstraintException(
            'Cannot complete operation because linked records exist.',
          );
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold((failure) {
            expect(failure, isA<LinkedRecordFailure>());
            expect(
              failure.message,
              equals('Cannot complete operation because linked records exist.'),
            );
          }, (_) => fail('Expected Left but got Right'));
          verify(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).called(1);
        },
      );

      test(
        'returns Left(UnexpectedFailure) when data source throws unexpected error',
        () async {
          // Arrange
          final exception = Exception('Some unexpected error');
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold((failure) {
            expect(failure, isA<UnexpectedFailure>());
          }, (_) => fail('Expected Left but got Right'));
          verify(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).called(1);
        },
      );

      test('forwards all parameters correctly to data source', () async {
        // Arrange
        const params = (
          detainId: 999,
          releaseByUserId: 42,
          applicationTypeFees: 123.45,
        );
        const result = 1000;
        when(
          () => mockDataSource.releaseDetainLicense(param: params),
        ).thenAnswer((_) async => result);

        // Act
        await repository.releaseDetainedLicense(params: params);

        // Assert
        verify(
          () => mockDataSource.releaseDetainLicense(param: params),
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
          () => mockDataSource.releaseDetainLicense(param: params),
        ).thenAnswer((_) async => result);

        // Act
        final resultFuture = await repository.releaseDetainedLicense(
          params: params,
        );

        // Assert
        expect(resultFuture, equals(const Right(result)));
        verify(
          () => mockDataSource.releaseDetainLicense(param: params),
        ).called(1);
      });

      test('calls data source exactly once', () async {
        // Arrange
        when(
          () => mockDataSource.releaseDetainLicense(param: tParams),
        ).thenAnswer((_) async => tResult);

        // Act
        await repository.releaseDetainedLicense(params: tParams);

        // Assert
        verify(
          () => mockDataSource.releaseDetainLicense(param: tParams),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      group('specific DatabaseQueryException messages from data source', () {
        test('maps "Detain record not found" to NotFoundFailure', () async {
          // Arrange
          const exception = RecordNotFoundException('Detain record not found.');
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "License not found" to NotFoundFailure', () async {
          // Arrange
          const exception = RecordNotFoundException('License not found.');
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test('maps "Driver not found" to NotFoundFailure', () async {
          // Arrange
          const exception = RecordNotFoundException('Driver not found.');
          when(
            () => mockDataSource.releaseDetainLicense(param: tParams),
          ).thenThrow(exception);

          // Act
          final result = await repository.releaseDetainedLicense(
            params: tParams,
          );

          // Assert
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left'),
          );
        });

        test(
          'maps "This license has already been released" to LocalDatabaseFailure',
          () async {
            // Arrange
            const exception = DatabaseQueryException(
              'This license has already been released.',
            );
            when(
              () => mockDataSource.releaseDetainLicense(param: tParams),
            ).thenThrow(exception);

            // Act
            final result = await repository.releaseDetainedLicense(
              params: tParams,
            );

            // Assert
            result.fold(
              (failure) => expect(failure, isA<LocalDatabaseFailure>()),
              (_) => fail('Expected Left'),
            );
          },
        );

        test(
          'maps "The driver does not have a valid person ID" to LocalDatabaseFailure',
          () async {
            // Arrange
            const exception = DatabaseQueryException(
              'The driver does not have a valid person ID.',
            );
            when(
              () => mockDataSource.releaseDetainLicense(param: tParams),
            ).thenThrow(exception);

            // Act
            final result = await repository.releaseDetainedLicense(
              params: tParams,
            );

            // Assert
            result.fold(
              (failure) => expect(failure, isA<LocalDatabaseFailure>()),
              (_) => fail('Expected Left'),
            );
          },
        );

        test(
          'maps "Failed to create the release application" to LocalDatabaseFailure',
          () async {
            // Arrange
            const exception = DatabaseQueryException(
              'Failed to create the release application.',
            );
            when(
              () => mockDataSource.releaseDetainLicense(param: tParams),
            ).thenThrow(exception);

            // Act
            final result = await repository.releaseDetainedLicense(
              params: tParams,
            );

            // Assert
            result.fold(
              (failure) => expect(failure, isA<LocalDatabaseFailure>()),
              (_) => fail('Expected Left'),
            );
          },
        );

        test(
          'maps "Failed to update detain license" to LocalDatabaseFailure',
          () async {
            // Arrange
            const exception = DatabaseQueryException(
              'Failed to update detain license.',
            );
            when(
              () => mockDataSource.releaseDetainLicense(param: tParams),
            ).thenThrow(exception);

            // Act
            final result = await repository.releaseDetainedLicense(
              params: tParams,
            );

            // Assert
            result.fold(
              (failure) => expect(failure, isA<LocalDatabaseFailure>()),
              (_) => fail('Expected Left'),
            );
          },
        );
      });
    });
  });
}
