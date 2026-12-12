import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/replace_license/data/data_sources/replace_license_data_source.dart';
import 'package:dvld/features/applications/replace_license/data/repository_impl/replace_license_repository_impl.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/param/type_def.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReplaceLicenseDataSource extends Mock
    implements ReplaceLicenseDataSource {}

void main() {
  group('ReplaceLicenseRepositoryImpl', () {
    late MockReplaceLicenseDataSource mockDataSource;
    late ReplaceLicenseRepositoryImpl repository;

    const tOldLicenseId = 123;
    const tReason = IssueReason.replacementForLost;
    const tCreatedByUserId = 42;
    const tApplicationFee = 50.0;

    final tReplaceLicenseParam = (
      oldLicenseId: tOldLicenseId,
      reason: tReason,
      createdByUserId: tCreatedByUserId,
      applicationFee: tApplicationFee,
    );

    final tReplaceLicenseResult = (applicationId: 456, newLicenseId: 789);

    setUpAll(() {
      registerFallbackValue((
        oldLicenseId: 0,
        reason: IssueReason.firstTime,
        createdByUserId: 0,
        applicationFee: 0.0,
      ));
    });

    setUp(() {
      mockDataSource = MockReplaceLicenseDataSource();
      repository = ReplaceLicenseRepositoryImpl(mockDataSource);
    });

    group('createReplaceLicense', () {
      test(
        'returns Right(ReplaceLicenseResult) when data source succeeds',
        () async {
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenAnswer((_) async => tReplaceLicenseResult);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(
            result,
            equals(Right<Failure, ReplaceLicenseResult>(tReplaceLicenseResult)),
          );
        },
      );

      test(
        'returns Right with correct applicationId and newLicenseId',
        () async {
          final customResult = (applicationId: 999, newLicenseId: 888);
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenAnswer((_) async => customResult);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          result.fold((failure) => fail('Expected Right, got Left($failure)'), (
            result,
          ) {
            expect(result.applicationId, equals(999));
            expect(result.newLicenseId, equals(888));
          });
        },
      );

      test(
        'returns Left(NotFoundFailure) when data source throws RecordNotFoundException for license',
        () async {
          const tException = RecordNotFoundException('License not found.');
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<NotFoundFailure>());
            expect(failure.message, equals('License not found.'));
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(NotFoundFailure) when data source throws RecordNotFoundException for driver',
        () async {
          const tException = RecordNotFoundException('Driver not found.');
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<NotFoundFailure>());
            expect(failure.message, equals('Driver not found.'));
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException for inactive license',
        () async {
          const tException = DatabaseQueryException(
            'The old license is not active.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(failure.message, equals('The old license is not active.'));
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException for invalid person ID',
        () async {
          const tException = DatabaseQueryException(
            'The driver does not have a valid person ID.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(
              failure.message,
              equals('The driver does not have a valid person ID.'),
            );
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException for failed application creation',
        () async {
          const tException = DatabaseQueryException(
            'Failed to create the replacement application.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(
              failure.message,
              equals('Failed to create the replacement application.'),
            );
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException for failed license creation',
        () async {
          const tException = DatabaseQueryException(
            'Failed to create the replacement license.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(
              failure.message,
              equals('Failed to create the replacement license.'),
            );
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(LocalDatabaseFailure) when data source throws DatabaseQueryException for failed deactivation',
        () async {
          const tException = DatabaseQueryException(
            'The old license could not be deactivated.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<LocalDatabaseFailure>());
            expect(
              failure.message,
              equals('The old license could not be deactivated.'),
            );
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(DuplicateEntryFailure) when data source throws DuplicateRecordException',
        () async {
          const tException = DuplicateRecordException(
            'Record already exists and violates a unique constraint.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<DuplicateEntryFailure>());
            expect(
              failure.message,
              equals('Record already exists and violates a unique constraint.'),
            );
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(LinkedRecordFailure) when data source throws ForeignKeyConstraintException',
        () async {
          const tException = ForeignKeyConstraintException(
            'Cannot complete operation because linked records exist.',
          );
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(tException);

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<LinkedRecordFailure>());
            expect(
              failure.message,
              equals('Cannot complete operation because linked records exist.'),
            );
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test(
        'returns Left(UnexpectedFailure) when data source throws unexpected exception',
        () async {
          when(
            () => mockDataSource.createReplaceLicense(
              replaceLicenseParam: tReplaceLicenseParam,
            ),
          ).thenThrow(Exception('Unexpected error'));

          final result = await repository.createReplaceLicense(
            licenseParam: tReplaceLicenseParam,
          );

          expect(result, isA<Left<Failure, ReplaceLicenseResult>>());
          result.fold((failure) {
            expect(failure, isA<UnexpectedFailure>());
          }, (_) => fail('Expected Left, got Right'));
        },
      );

      test('calls data source with correct parameters', () async {
        when(
          () => mockDataSource.createReplaceLicense(
            replaceLicenseParam: tReplaceLicenseParam,
          ),
        ).thenAnswer((_) async => tReplaceLicenseResult);

        await repository.createReplaceLicense(
          licenseParam: tReplaceLicenseParam,
        );

        verify(
          () => mockDataSource.createReplaceLicense(
            replaceLicenseParam: tReplaceLicenseParam,
          ),
        ).called(1);
      });

      test('calls data source exactly once', () async {
        when(
          () => mockDataSource.createReplaceLicense(
            replaceLicenseParam: tReplaceLicenseParam,
          ),
        ).thenAnswer((_) async => tReplaceLicenseResult);

        await repository.createReplaceLicense(
          licenseParam: tReplaceLicenseParam,
        );

        verify(
          () => mockDataSource.createReplaceLicense(
            replaceLicenseParam: tReplaceLicenseParam,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('forwards different parameters correctly', () async {
        final customParam = (
          oldLicenseId: 999,
          reason: IssueReason.replacementForDamaged,
          createdByUserId: 111,
          applicationFee: 75.5,
        );
        when(
          () => mockDataSource.createReplaceLicense(
            replaceLicenseParam: customParam,
          ),
        ).thenAnswer((_) async => tReplaceLicenseResult);

        await repository.createReplaceLicense(licenseParam: customParam);

        verify(
          () => mockDataSource.createReplaceLicense(
            replaceLicenseParam: customParam,
          ),
        ).called(1);
      });
    });
  });
}
