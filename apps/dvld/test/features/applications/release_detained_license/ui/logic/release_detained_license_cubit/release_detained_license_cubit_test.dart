import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show NotFoundFailure, LocalDatabaseFailure;
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/release_detained_license/domain/entities/release_detained_license_read_entity.dart';
import 'package:dvld/features/applications/release_detained_license/domain/use_case/get_release_details_use_case.dart';
import 'package:dvld/features/applications/release_detained_license/domain/use_case/release_detained_license_use_case.dart';
import 'package:dvld/features/applications/release_detained_license/ui/logic/release_detained_license_cubit/release_detained_license_cubit.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart'
    show LoginEntity;
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetReleaseDetailsUseCase extends Mock
    implements GetReleaseDetailsUseCase {}

class MockIsLicenseDetainedUseCase extends Mock
    implements IsLicenseDetainedUseCase {}

class MockReleaseDetainedLicenseUseCase extends Mock
    implements ReleaseDetainedLicenseUseCase {}

void main() {
  group('ReleaseDetainedLicenseCubit', () {
    late MockGetReleaseDetailsUseCase mockGetReleaseDetailsUseCase;
    late MockIsLicenseDetainedUseCase mockIsLicenseDetainedUseCase;
    late MockReleaseDetainedLicenseUseCase mockReleaseDetainedLicenseUseCase;
    late ReleaseDetainedLicenseCubit cubit;

    late DetainLicensesEntity tDetainLicense;
    late LoginEntity tLoginEntity;
    late ApplicationTypeEntity tApplicationTypeEntity;
    late UserEntity tUserEntity;
    late ReleaseDetainedLicenseReadEntity tReleaseEntity;

    setUpAll(() {
      registerFallbackValue(const (
        detainId: 0,
        releaseByUserId: 0,
        applicationTypeFees: 0.0,
      ));
      registerFallbackValue(const (applicationId: 0, newLicenseId: 0));
    });

    setUp(() {
      mockGetReleaseDetailsUseCase = MockGetReleaseDetailsUseCase();
      mockIsLicenseDetainedUseCase = MockIsLicenseDetainedUseCase();
      mockReleaseDetainedLicenseUseCase = MockReleaseDetainedLicenseUseCase();

      cubit = ReleaseDetainedLicenseCubit(
        mockGetReleaseDetailsUseCase,
        mockIsLicenseDetainedUseCase,
        mockReleaseDetainedLicenseUseCase,
      );

      tDetainLicense = DetainLicensesEntity(
        detainLicenseID: 10,
        licenseID: 100,
        fineFees: 50.0,
        detainDate: DateTime(2024, 1, 15),
        isReleased: 0,
        createdByUserID: 5,
        releaseDate: null,
        releasedByUserID: null,
        releasedByApplicationID: null,
      );

      tLoginEntity = const LoginEntity(
        userId: 42,
        personId: 50,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );

      tApplicationTypeEntity = ApplicationTypeEntity(
        applicationTypeId: 5,
        applicationTypeTitle: 'Release Detained Local Driving License',
        applicationTypeFees: 30.0,
      );

      tUserEntity = const UserEntity(
        userID: 5,
        personID: 50,
        userName: 'detain_user',
        password: 'detain_pass',
        isActive: true,
      );

      tReleaseEntity = ReleaseDetainedLicenseReadEntity(
        detainLicensesEntity: tDetainLicense,
        applicationTypeEntity: tApplicationTypeEntity,
        loginEntity: tLoginEntity,
        userEntity: tUserEntity,
      );
    });

    tearDown(() {
      cubit.close();
    });

    group('initial state', () {
      test('emits ReleaseDetainedLicenseCubitInitial as initial state', () {
        expect(cubit.state, isA<ReleaseDetainedLicenseCubitInitial>());
      });
    });

    group('getReleaseDetails', () {
      const int tLicenseId = 1;
      const int tZeroLicenseId = 0;

      test('does nothing when licenseId is 0', () async {
        // Act
        await cubit.getReleaseDetails(tZeroLicenseId);

        // Assert
        expect(cubit.state, isA<ReleaseDetainedLicenseCubitInitial>());
        verifyNever(() => mockIsLicenseDetainedUseCase.call(any()));
        verifyNever(() => mockGetReleaseDetailsUseCase.call(licenseId: any()));
      });

      group('license not detained', () {
        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Loading, Loaded(canRelease=false, errorMessage)] '
          'when license is not detained',
          build: () {
            when(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).thenAnswer((_) async => const Right(false));
            return cubit;
          },
          act: (cubit) => cubit.getReleaseDetails(tLicenseId),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitLoading>(),
            isA<ReleaseDetainedLicenseCubitLoaded>()
                .having((s) => s.canRelease, 'canRelease', false)
                .having(
                  (s) => s.errorMessage,
                  'errorMessage',
                  'Selected license is not detained , choose another license to release.',
                ),
          ],
          verify: (_) {
            verify(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).called(1);
            verifyNever(
              () => mockGetReleaseDetailsUseCase.call(licenseId: any()),
            );
          },
        );
      });

      group('license detained - getReleaseDetailsUseCase succeeds', () {
        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Loading, Loaded(canRelease=true, releaseDetLiReadEntity)] '
          'when license is detained and getReleaseDetailsUseCase succeeds',
          build: () {
            when(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).thenAnswer((_) async => const Right(true));
            when(
              () => mockGetReleaseDetailsUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => Right(tReleaseEntity));
            return cubit;
          },
          act: (cubit) => cubit.getReleaseDetails(tLicenseId),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitLoading>(),
            isA<ReleaseDetainedLicenseCubitLoaded>()
                .having((s) => s.canRelease, 'canRelease', true)
                .having(
                  (s) => s.releaseDetLiReadEntity,
                  'releaseDetLiReadEntity',
                  equals(tReleaseEntity),
                )
                .having((s) => s.errorMessage, 'errorMessage', isNull),
          ],
          verify: (_) {
            verify(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).called(1);
            verify(
              () => mockGetReleaseDetailsUseCase.call(licenseId: tLicenseId),
            ).called(1);
          },
        );
      });

      group('license detained - getReleaseDetailsUseCase fails', () {
        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Loading, Failure] when getReleaseDetailsUseCase returns Left(Failure)',
          build: () {
            when(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).thenAnswer((_) async => const Right(true));
            const failure = NotFoundFailure('License not found');
            when(
              () => mockGetReleaseDetailsUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          act: (cubit) => cubit.getReleaseDetails(tLicenseId),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitLoading>(),
            isA<ReleaseDetainedLicenseCubitFailure>().having(
              (s) => s.message,
              'message',
              'License not found',
            ),
          ],
          verify: (_) {
            verify(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).called(1);
            verify(
              () => mockGetReleaseDetailsUseCase.call(licenseId: tLicenseId),
            ).called(1);
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Loading, Failure] with LocalDatabaseFailure message',
          build: () {
            when(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).thenAnswer((_) async => const Right(true));
            const failure = LocalDatabaseFailure('Database error');
            when(
              () => mockGetReleaseDetailsUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          act: (cubit) => cubit.getReleaseDetails(tLicenseId),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitLoading>(),
            isA<ReleaseDetainedLicenseCubitFailure>().having(
              (s) => s.message,
              'message',
              'Database error',
            ),
          ],
        );
      });

      group('isLicenseDetainedUseCase fails', () {
        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Loading, Failure] when isLicenseDetainedUseCase returns Left(Failure)',
          build: () {
            const failure = NotFoundFailure('Detained license not found');
            when(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          act: (cubit) => cubit.getReleaseDetails(tLicenseId),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitLoading>(),
            isA<ReleaseDetainedLicenseCubitFailure>().having(
              (s) => s.message,
              'message',
              'Detained license not found',
            ),
          ],
          verify: (_) {
            verify(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).called(1);
            verifyNever(
              () => mockGetReleaseDetailsUseCase.call(licenseId: any()),
            );
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Loading, Failure] with LocalDatabaseFailure message',
          build: () {
            const failure = LocalDatabaseFailure('Database error');
            when(
              () => mockIsLicenseDetainedUseCase.call(tLicenseId),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          act: (cubit) => cubit.getReleaseDetails(tLicenseId),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitLoading>(),
            isA<ReleaseDetainedLicenseCubitFailure>().having(
              (s) => s.message,
              'message',
              'Database error',
            ),
          ],
        );
      });
    });

    group('releaseDetainedLicense', () {
      const int tNewApplicationId = 200;

      group('success - when state is Loaded with canRelease=true', () {
        late ReleaseDetainedLicenseCubitLoaded loadedState;

        setUp(() {
          loadedState = ReleaseDetainedLicenseCubitLoaded(
            releaseDetLiReadEntity: tReleaseEntity,
            canRelease: true,
            errorMessage: null,
          );
        });

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Processing, Success] when releaseDetainedLicense succeeds',
          build: () {
            when(
              () => mockReleaseDetainedLicenseUseCase.call(any()),
            ).thenAnswer((_) async => const Right(tNewApplicationId));
            return cubit;
          },
          seed: () => loadedState,
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitProcessing>().having(
              (s) => s.releaseDetLiPrevState,
              'releaseDetLiPrevState',
              equals(loadedState),
            ),
            isA<ReleaseDetainedLicenseCubitSuccess>()
                .having(
                  (s) => s.releaseDetLiPrevState,
                  'releaseDetLiPrevState',
                  equals(loadedState),
                )
                .having(
                  (s) => s.applicationID,
                  'applicationID',
                  tNewApplicationId,
                ),
          ],
          verify: (_) {
            verify(
              () => mockReleaseDetainedLicenseUseCase.call((
                detainId: 10,
                releaseByUserId: 42,
                applicationTypeFees: 30.0,
              )),
            ).called(1);
          },
        );
      });

      group('failure', () {
        late ReleaseDetainedLicenseCubitLoaded loadedState;

        setUp(() {
          loadedState = ReleaseDetainedLicenseCubitLoaded(
            releaseDetLiReadEntity: tReleaseEntity,
            canRelease: true,
            errorMessage: null,
          );
        });

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'emits [Processing, Failure] when use case returns Left(Failure)',
          build: () {
            const failure = LocalDatabaseFailure('Failed to release license');
            when(
              () => mockReleaseDetainedLicenseUseCase.call(any()),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          seed: () => loadedState,
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [
            isA<ReleaseDetainedLicenseCubitProcessing>(),
            isA<ReleaseDetainedLicenseCubitFailure>().having(
              (s) => s.message,
              'message',
              'Failed to release license',
            ),
          ],
          verify: (_) {
            verify(
              () => mockReleaseDetainedLicenseUseCase.call(any()),
            ).called(1);
          },
        );
      });

      group('edge cases', () {
        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when state is Initial',
          build: () {
            return cubit;
          },
          seed: () => ReleaseDetainedLicenseCubitInitial(),
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when state is Loading',
          build: () {
            return cubit;
          },
          seed: () => ReleaseDetainedLicenseCubitLoading(),
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when state is Failure',
          build: () {
            return cubit;
          },
          seed: () =>
              const ReleaseDetainedLicenseCubitFailure(message: 'Error'),
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when state is Success',
          build: () {
            return cubit;
          },
          seed: () {
            final loadedState = ReleaseDetainedLicenseCubitLoaded(
              releaseDetLiReadEntity: tReleaseEntity,
              canRelease: true,
            );
            return ReleaseDetainedLicenseCubitSuccess(
              releaseDetLiPrevState: loadedState,
              applicationID: 100,
            );
          },
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when state is Loaded but canRelease is false',
          build: () {
            return cubit;
          },
          seed: () => ReleaseDetainedLicenseCubitLoaded(
            releaseDetLiReadEntity: tReleaseEntity,
            canRelease: false,
            errorMessage: 'Some error',
          ),
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when releaseDetLiReadEntity is null',
          build: () {
            when(
              () => mockReleaseDetainedLicenseUseCase.call(any()),
            ).thenAnswer((_) async => const Right(tNewApplicationId));
            return cubit;
          },
          seed: () => ReleaseDetainedLicenseCubitLoaded(
            releaseDetLiReadEntity: null,
            canRelease: true,
            errorMessage: null,
          ),
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when detainLicenseID is null',
          build: () {
            when(
              () => mockReleaseDetainedLicenseUseCase.call(any()),
            ).thenAnswer((_) async => const Right(tNewApplicationId));
            return cubit;
          },
          seed: () {
            final detainWithNullId = DetainLicensesEntity(
              detainLicenseID: null,
              licenseID: tDetainLicense.licenseID,
              fineFees: tDetainLicense.fineFees,
              detainDate: tDetainLicense.detainDate,
              isReleased: tDetainLicense.isReleased,
              createdByUserID: tDetainLicense.createdByUserID,
              releaseDate: tDetainLicense.releaseDate,
              releasedByUserID: tDetainLicense.releasedByUserID,
              releasedByApplicationID: tDetainLicense.releasedByApplicationID,
            );
            final entityWithNullDetain = ReleaseDetainedLicenseReadEntity(
              detainLicensesEntity: detainWithNullId,
              applicationTypeEntity: tApplicationTypeEntity,
              loginEntity: tLoginEntity,
              userEntity: tUserEntity,
            );
            return ReleaseDetainedLicenseCubitLoaded(
              releaseDetLiReadEntity: entityWithNullDetain,
              canRelease: true,
              errorMessage: null,
            );
          },
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );

        blocTest<ReleaseDetainedLicenseCubit, ReleaseDetainedLicenseCubitState>(
          'does nothing when loginEntity userId is null',
          build: () {
            when(
              () => mockReleaseDetainedLicenseUseCase.call(any()),
            ).thenAnswer((_) async => const Right(tNewApplicationId));
            return cubit;
          },
          seed: () {
            final loginWithNullId = const LoginEntity(
              userId: null,
              personId: 50,
              userName: 'test_user',
              password: 'password123',
              isActive: true,
            );
            final entityWithNullLogin = ReleaseDetainedLicenseReadEntity(
              detainLicensesEntity: tDetainLicense,
              applicationTypeEntity: tApplicationTypeEntity,
              loginEntity: loginWithNullId,
              userEntity: tUserEntity,
            );
            return ReleaseDetainedLicenseCubitLoaded(
              releaseDetLiReadEntity: entityWithNullLogin,
              canRelease: true,
              errorMessage: null,
            );
          },
          act: (cubit) => cubit.releaseDetainedLicense(),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockReleaseDetainedLicenseUseCase.call(any()));
          },
        );
      });
    });
  });
}
