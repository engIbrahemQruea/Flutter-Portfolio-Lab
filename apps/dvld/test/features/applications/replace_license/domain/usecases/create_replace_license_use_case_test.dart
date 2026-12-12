import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/param/type_def.dart';
import 'package:dvld/features/applications/replace_license/domain/repositories/replace_license_repository.dart'
    as replace_license_repo;
import 'package:dvld/features/applications/replace_license/domain/use_cases/create_replace_license_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReplaceLicenseRepository extends Mock
    implements replace_license_repo.ReplaceLicenseRepository {}

void main() {
  group('CreateReplaceLicenseUseCase', () {
    late MockReplaceLicenseRepository mockRepository;
    late CreateReplaceLicenseUseCase useCase;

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

    final tReplaceLicenseResult = (
      applicationId: 456,
      newLicenseId: 789,
    );

    setUpAll(() {
      registerFallbackValue((
        oldLicenseId: 0,
        reason: IssueReason.firstTime,
        createdByUserId: 0,
        applicationFee: 0.0,
      ));
    });

    setUp(() {
      mockRepository = MockReplaceLicenseRepository();
      useCase = CreateReplaceLicenseUseCase(mockRepository);
    });

    group('Successful Results', () {
      test('returns Right(ReplaceLicenseResult) when repository call succeeds', () async {
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        final result = await useCase.call(tReplaceLicenseParam);

        expect(result, equals(Right<Failure, ReplaceLicenseResult>(tReplaceLicenseResult)));
      });

      test('returns Right with correct applicationId and newLicenseId', () async {
        final customResult = (applicationId: 999, newLicenseId: 888);
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Right(customResult));

        final result = await useCase.call(tReplaceLicenseParam);

        result.fold(
          (failure) => fail('Expected Right, got Left($failure)'),
          (result) {
            expect(result.applicationId, equals(999));
            expect(result.newLicenseId, equals(888));
          },
        );
      });
    });

    group('Failure Results', () {
      test('returns Left(Failure) when repository returns failure', () async {
        const tFailure = LocalDatabaseFailure('Failed to create replacement license');
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Left(tFailure));

        final result = await useCase.call(tReplaceLicenseParam);

        expect(result, equals(Left<Failure, ReplaceLicenseResult>(tFailure)));
      });

      test('returns Left with different failure types', () async {
        const tFailure = BusinessRuleFailure('License cannot be replaced');
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Left(tFailure));

        final result = await useCase.call(tReplaceLicenseParam);

        expect(result, equals(Left<Failure, ReplaceLicenseResult>(tFailure)));
      });

      test('returns Left(NotFoundFailure) when license not found', () async {
        const tFailure = NotFoundFailure('Original license not found');
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Left(tFailure));

        final result = await useCase.call(tReplaceLicenseParam);

        expect(result, equals(Left<Failure, ReplaceLicenseResult>(tFailure)));
      });

      test('returns Left(DuplicateEntryFailure) when duplicate replacement', () async {
        const tFailure = DuplicateEntryFailure('Replacement already exists');
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Left(tFailure));

        final result = await useCase.call(tReplaceLicenseParam);

        expect(result, equals(Left<Failure, ReplaceLicenseResult>(tFailure)));
      });
    });

    group('Repository Interaction', () {
      test('calls createReplaceLicense with correct parameters', () async {
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        await useCase.call(tReplaceLicenseParam);

        verify(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .called(1);
      });

      test('calls repository exactly once', () async {
        when(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        await useCase.call(tReplaceLicenseParam);

        verify(() => mockRepository.createReplaceLicense(licenseParam: tReplaceLicenseParam))
            .called(1);
        verifyNoMoreInteractions(mockRepository);
      });
    });

    group('Input Handling', () {
      test('accepts different issueReason values', () async {
        when(() => mockRepository.createReplaceLicense(
              licenseParam: any(named: 'licenseParam'),
            ))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        for (final reason in IssueReason.values) {
          final param = (
            oldLicenseId: tOldLicenseId,
            reason: reason,
            createdByUserId: tCreatedByUserId,
            applicationFee: tApplicationFee,
          );
          final result = await useCase.call(param);
          expect(result, isA<Right<Failure, ReplaceLicenseResult>>());
        }
      });

      test('passes all parameter fields correctly', () async {
        final customParam = (
          oldLicenseId: 999,
          reason: IssueReason.replacementForDamaged,
          createdByUserId: 111,
          applicationFee: 75.5,
        );
        when(() => mockRepository.createReplaceLicense(licenseParam: customParam))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        await useCase.call(customParam);

        verify(() => mockRepository.createReplaceLicense(licenseParam: customParam))
            .called(1);
      });

      test('handles zero applicationFee', () async {
        final zeroFeeParam = (
          oldLicenseId: tOldLicenseId,
          reason: tReason,
          createdByUserId: tCreatedByUserId,
          applicationFee: 0.0,
        );
        when(() => mockRepository.createReplaceLicense(licenseParam: zeroFeeParam))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        final result = await useCase.call(zeroFeeParam);

        expect(result, isA<Right<Failure, ReplaceLicenseResult>>());
      });

      test('handles large numeric values', () async {
        final largeParam = (
          oldLicenseId: 999999,
          reason: tReason,
          createdByUserId: 888888,
          applicationFee: 9999.99,
        );
        when(() => mockRepository.createReplaceLicense(licenseParam: largeParam))
            .thenAnswer((_) async => Right(tReplaceLicenseResult));

        final result = await useCase.call(largeParam);

        expect(result, isA<Right<Failure, ReplaceLicenseResult>>());
      });
    });
  });
}