import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/replace_license/domain/use_cases/init_replace_license_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

void main() {
  group('InitReplaceLicenseUseCase', () {
    late MockLicenseRepository mockLicenseRepository;
    late MockGetDataSharedPrefUseCase mockGetDataSharedPrefUseCase;
    late InitReplaceLicenseUseCase useCase;

    const tOldLicenseId = 123;
    const tIssueReason = IssueReason.replacementForLost;
    const tSharedPrefKey = 'CURRENT_USER';

    late LicenseEntity tLicenseEntity;
    late LoginEntity tLoginEntity;

    final tIssueDate = DateTime(2020, 1, 1);
    final tExpirationDate = DateTime(2099, 1, 1);
    final tLicenseIssueDate = DateTime(2020, 1, 15);
    final tLicenseExpirationDate = DateTime(2099, 1, 15);

    setUpAll(() {
      registerFallbackValue(
        LicenseEntity(
          licenseID: 0,
          applicationId: 0,
          driverId: 0,
          licenseClass: 0,
          issueDate: tIssueDate,
          expirationDate: tExpirationDate,
          notes: null,
          paidFees: 0.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 0,
        ),
      );
      registerFallbackValue(
        const LoginEntity(
          userId: 0,
          personId: 0,
          userName: '',
          password: '',
          isActive: true,
        ),
      );
    });

    setUp(() {
      mockLicenseRepository = MockLicenseRepository();
      mockGetDataSharedPrefUseCase = MockGetDataSharedPrefUseCase();
      useCase = InitReplaceLicenseUseCase(
        mockLicenseRepository,
        mockGetDataSharedPrefUseCase,
      );

      tLicenseEntity = LicenseEntity(
        licenseID: 123,
        applicationId: 10,
        driverId: 100,
        licenseClass: 3,
        issueDate: tLicenseIssueDate,
        expirationDate: tLicenseExpirationDate,
        notes: 'Test license',
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 5,
      );

      tLoginEntity = const LoginEntity(
        userId: 42,
        personId: 50,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );

      when(
        () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
      ).thenAnswer((_) async => tLoginEntity);
    });

    group('Successful Results', () {
      test(
        'returns Right(ReplaceLicenseEntity) when license fetch succeeds and user data exists',
        () async {
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));
          when(
            () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
          ).thenAnswer((_) async => tLoginEntity);

          final result = await useCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tIssueReason,
          );

          expect(result, isA<Right<Failure, dynamic>>());
          result.fold((failure) => fail('Expected Right, got Left($failure)'), (
            entity,
          ) {
            expect(entity.licenseEntity, equals(tLicenseEntity));
            expect(entity.loginEntity, equals(tLoginEntity));
          });
        },
      );

      test(
        'returns Right(ReplaceLicenseEntity) with correct computed properties',
        () async {
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer(
            (_) async => Right<Failure, LicenseEntity>(tLicenseEntity),
          );
          when(
            () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
          ).thenAnswer((_) async => tLoginEntity);

          final result = await useCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tIssueReason,
          );

          result.fold((failure) => fail('Expected Right, got Left($failure)'), (
            entity,
          ) {
            expect(entity.isLicenseExpired, isFalse);
            expect(entity.isLicenseActive, isTrue);
            expect(entity.currentUserId, equals(tLoginEntity.userId));
            expect(entity.currentUserName, equals(tLoginEntity.userName));
          });
        },
      );
    });

    group('Failure Results', () {
      test(
        'returns Left(Failure) when license repository returns failure',
        () async {
          const tFailure = NotFoundFailure('License not found');
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer(
            (_) async => const Left<Failure, LicenseEntity>(tFailure),
          );

          final result = await useCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tIssueReason,
          );

          result.fold(
            (failure) => expect(failure, equals(tFailure)),
            (_) => fail('Expected Left, got Right'),
          );
        },
      );

      test('returns Left(Failure) with different failure types', () async {
        const tFailure = LocalDatabaseFailure('Database error');
        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => const Left<Failure, LicenseEntity>(tFailure));

        final result = await useCase.call(
          oldLicenseId: tOldLicenseId,
          issueReason: tIssueReason,
        );

        result.fold(
          (failure) => expect(failure, equals(tFailure)),
          (_) => fail('Expected Left, got Right'),
        );
      });

      test(
        'returns Right(ReplaceLicenseEntity) when getDataSharedPrefUseCase returns user data',
        () async {
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer(
            (_) async => Right<Failure, LicenseEntity>(tLicenseEntity),
          );
          when(
            () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
          ).thenAnswer((_) async => tLoginEntity);

          final result = await useCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tIssueReason,
          );

          expect(result, isA<Right<Failure, dynamic>>());
          result.fold(
            (failure) => fail('Expected Right, got Left($failure)'),
            (_) {},
          );
        },
      );
    });

    group('Repository Interaction', () {
      test('calls fetchLicenseInfoById with correct licenseId', () async {
        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
        ).thenAnswer((_) async => tLoginEntity);

        await useCase.call(
          oldLicenseId: tOldLicenseId,
          issueReason: tIssueReason,
        );

        verify(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).called(1);
      });

      test(
        'calls getDataSharedPrefUseCase with correct sharedPrefKey',
        () async {
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));
          when(
            () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
          ).thenAnswer((_) async => tLoginEntity);

          await useCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tIssueReason,
          );

          verify(
            () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
          ).called(1);
        },
      );

      test('calls each dependency exactly once', () async {
        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
        ).thenAnswer((_) async => tLoginEntity);

        await useCase.call(
          oldLicenseId: tOldLicenseId,
          issueReason: tIssueReason,
        );

        verify(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).called(1);
        verify(
          () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
        ).called(1);
        verifyNoMoreInteractions(mockLicenseRepository);
        verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
      });
    });

    group('Input Handling', () {
      test('accepts different issueReason values', () async {
        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
        ).thenAnswer((_) async => tLoginEntity);

        for (final reason in IssueReason.values) {
          final result = await useCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: reason,
          );
          expect(result, isA<Right<Failure, dynamic>>());
        }
      });

      test('passes oldLicenseId correctly to repository', () async {
        const differentLicenseId = 999;
        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: differentLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () => mockGetDataSharedPrefUseCase.call(stringKey: tSharedPrefKey),
        ).thenAnswer((_) async => tLoginEntity);

        await useCase.call(
          oldLicenseId: differentLicenseId,
          issueReason: tIssueReason,
        );

        verify(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: differentLicenseId,
          ),
        ).called(1);
      });
    });
  });
}
