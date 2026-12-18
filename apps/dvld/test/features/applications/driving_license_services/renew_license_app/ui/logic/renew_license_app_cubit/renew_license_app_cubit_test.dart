import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show LocalDatabaseFailure, NotFoundFailure;
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/renew_license_entity.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/use_case/init_renew_license_app_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/use_case/renew_license_app_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/ui/logic/renew_license_app_cubit/renew_license_app_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart'
    show LoginEntity;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInitRenewLicenseAppUseCase extends Mock
    implements InitRenewLicenseAppUseCase {}

class MockRenewLicenseAppUseCase extends Mock
    implements RenewLicenseAppUseCase {}

void main() {
  group('RenewLicenseAppCubit', () {
    late MockInitRenewLicenseAppUseCase mockInitRenewLicenseAppUseCase;
    late MockRenewLicenseAppUseCase mockRenewLicenseAppUseCase;
    late RenewLicenseAppCubit cubit;

    late LicenseEntity tLicenseEntity;
    late LicenseClassEntity tLicenseClassEntity;
    late LoginEntity tLoginEntity;
    late RenewLicenseEntity tRenewLicenseEntity;

    setUpAll(() {
      registerFallbackValue(const (
        oldLicenseId: 0,
        createdByUserId: 0,
        applicationFee: 0.0,
        notes: null,
      ));
      registerFallbackValue(const (applicationId: 0, newLicenseId: 0));
    });

    setUp(() {
      mockInitRenewLicenseAppUseCase = MockInitRenewLicenseAppUseCase();
      mockRenewLicenseAppUseCase = MockRenewLicenseAppUseCase();

      cubit = RenewLicenseAppCubit(
        mockInitRenewLicenseAppUseCase,
        mockRenewLicenseAppUseCase,
      );

      tLicenseEntity = LicenseEntity(
        licenseID: 1,
        applicationId: 10,
        driverId: 100,
        licenseClass: 3,
        issueDate: DateTime(2020, 1, 15),
        expirationDate: DateTime(2025, 1, 15),
        notes: 'Test license',
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 5,
      );

      tLicenseClassEntity = const LicenseClassEntity(
        licenseClassId: 3,
        className: 'Class 3 - Motorcycle',
        classDescription: 'Motorcycle license',
        minimumAllowedAge: 18,
        defaultValidityLength: 5,
        classFees: 30.0,
      );

      tLoginEntity = const LoginEntity(
        userId: 42,
        personId: 50,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );

      tRenewLicenseEntity = RenewLicenseEntity(
        tLicenseEntity,
        tLicenseClassEntity,
        50.0,
        tLoginEntity,
      );
    });

    tearDown(() {
      cubit.close();
    });

    group('initial state', () {
      test('emits RenewLicenseAppCubitInitial as initial state', () {
        expect(cubit.state, isA<RenewLicenseAppCubitInitial>());
      });
    });

    group('initRenewLicenseApp', () {
      const int tLicenseId = 1;

      group('success - license not expired', () {
        late LicenseEntity notExpiredLicense;
        late RenewLicenseEntity notExpiredEntity;

        setUp(() {
          notExpiredLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime(2030, 1, 15),
            isActive: true,
          );
          notExpiredEntity = RenewLicenseEntity(
            notExpiredLicense,
            tLicenseClassEntity,
            50.0,
            tLoginEntity,
          );
        });

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Loaded(canRenew=false, showLicenseInfoHistory=true, errorMessage)] '
          'when license is not expired',
          build: () {
            when(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => Right(notExpiredEntity));
            return cubit;
          },
          act: (cubit) => cubit.initRenewLicenseApp(licenseId: tLicenseId),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitLoaded>()
                .having((s) => s.canRenew, 'canRenew', false)
                .having(
                  (s) => s.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                )
                .having(
                  (s) => s.errorMessage,
                  'errorMessage',
                  contains('not yet expiared'),
                ),
          ],
          verify: (_) {
            verify(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).called(1);
          },
        );
      });

      group('success - license expired but not active', () {
        late LicenseEntity expiredInactiveLicense;
        late RenewLicenseEntity expiredInactiveEntity;

        setUp(() {
          expiredInactiveLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime(2020, 1, 1),
            isActive: false,
          );
          expiredInactiveEntity = RenewLicenseEntity(
            expiredInactiveLicense,
            tLicenseClassEntity,
            50.0,
            tLoginEntity,
          );
        });

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Loaded(canRenew=false, showLicenseInfoHistory=true, errorMessage)] '
          'when license is expired but not active',
          build: () {
            when(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => Right(expiredInactiveEntity));
            return cubit;
          },
          act: (cubit) => cubit.initRenewLicenseApp(licenseId: tLicenseId),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitLoaded>()
                .having((s) => s.canRenew, 'canRenew', false)
                .having(
                  (s) => s.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                )
                .having(
                  (s) => s.errorMessage,
                  'errorMessage',
                  contains('Not Active'),
                ),
          ],
        );
      });

      group('success - license expired and active (can renew)', () {
        late LicenseEntity expiredActiveLicense;
        late RenewLicenseEntity expiredActiveEntity;

        setUp(() {
          expiredActiveLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime(2020, 1, 1),
            isActive: true,
          );
          expiredActiveEntity = RenewLicenseEntity(
            expiredActiveLicense,
            tLicenseClassEntity,
            50.0,
            tLoginEntity,
          );
        });

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Loaded(canRenew=true, showLicenseInfoHistory=true, errorMessage=null)] '
          'when license is expired and active',
          build: () {
            when(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => Right(expiredActiveEntity));
            return cubit;
          },
          act: (cubit) => cubit.initRenewLicenseApp(licenseId: tLicenseId),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitLoaded>()
                .having((s) => s.canRenew, 'canRenew', true)
                .having(
                  (s) => s.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                )
                .having((s) => s.errorMessage, 'errorMessage', isNull),
          ],
          verify: (_) {
            verify(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).called(1);
          },
        );
      });

      group('failure', () {
        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Failure] when use case returns Left(Failure)',
          build: () {
            const failure = NotFoundFailure('License not found');
            when(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          act: (cubit) => cubit.initRenewLicenseApp(licenseId: tLicenseId),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'License not found',
            ),
          ],
          verify: (_) {
            verify(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).called(1);
          },
        );

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Failure] with LocalDatabaseFailure message',
          build: () {
            const failure = LocalDatabaseFailure('Database error');
            when(
              () => mockInitRenewLicenseAppUseCase.call(licenseId: tLicenseId),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          act: (cubit) => cubit.initRenewLicenseApp(licenseId: tLicenseId),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'Database error',
            ),
          ],
        );
      });
    });

    group('renewLicense', () {
      const String tNotes = 'Test notes';
      final tRenewResult = (applicationId: 200, newLicenseId: 300);

      group('success - when state is Loaded with canRenew=true', () {
        late LicenseEntity expiredActiveLicense;
        late RenewLicenseEntity expiredActiveEntity;
        late RenewLicenseAppCubitLoaded loadedState;

        setUp(() {
          expiredActiveLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime(2020, 1, 1),
            isActive: true,
          );
          expiredActiveEntity = RenewLicenseEntity(
            expiredActiveLicense,
            tLicenseClassEntity,
            50.0,
            tLoginEntity,
          );
          loadedState = RenewLicenseAppCubitLoaded(
            renewLicenseEntity: expiredActiveEntity,
            canRenew: true,
            showLicenseInfoHistory: true,
            errorMessage: null,
          );
        });

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Success] when renewLicense succeeds',
          build: () {
            when(
              () => mockRenewLicenseAppUseCase.call(any()),
            ).thenAnswer((_) async => Right(tRenewResult));
            return cubit;
          },
          seed: () => loadedState,
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitSuccess>()
                .having(
                  (s) => s.renewLicensePrevious.canRenew,
                  'canRenew',
                  false,
                )
                .having(
                  (s) => s.renewLicensePrevious.showLicenseInfo,
                  'showLicenseInfo',
                  true,
                )
                .having(
                  (s) => s.renewLicensePrevious.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                )
                .having(
                  (s) => s.filterWidgetEnable,
                  'filterWidgetEnable',
                  false,
                ),
          ],
          verify: (_) {
            verify(
              () => mockRenewLicenseAppUseCase.call((
                oldLicenseId: 1,
                createdByUserId: 42,
                applicationFee: 50.0,
                notes: 'Test notes',
              )),
            ).called(1);
          },
        );
      });

      group('failure', () {
        late RenewLicenseAppCubitLoaded loadedState;

        setUp(() {
          final expiredActiveLicense = tLicenseEntity.copyWith(
            expirationDate: DateTime(2020, 1, 1),
            isActive: true,
          );
          final expiredActiveEntity = RenewLicenseEntity(
            expiredActiveLicense,
            tLicenseClassEntity,
            50.0,
            tLoginEntity,
          );
          loadedState = RenewLicenseAppCubitLoaded(
            renewLicenseEntity: expiredActiveEntity,
            canRenew: true,
            showLicenseInfoHistory: true,
            errorMessage: null,
          );
        });

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'emits [Loading, Failure] when use case returns Left(Failure)',
          build: () {
            const failure = LocalDatabaseFailure('Failed to renew license');
            when(
              () => mockRenewLicenseAppUseCase.call(any()),
            ).thenAnswer((_) async => const Left(failure));
            return cubit;
          },
          seed: () => loadedState,
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [
            isA<RenewLicenseAppCubitLoading>(),
            isA<RenewLicenseAppCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'Failed to renew license',
            ),
          ],
          verify: (_) {
            verify(() => mockRenewLicenseAppUseCase.call(any())).called(1);
          },
        );
      });

      group('edge cases', () {
        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'does nothing when state is not Loaded',
          build: () {
            return cubit;
          },
          seed: () => RenewLicenseAppCubitInitial(),
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockRenewLicenseAppUseCase.call(any()));
          },
        );

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'does nothing when state is Loading',
          build: () {
            return cubit;
          },
          seed: () => RenewLicenseAppCubitLoading(),
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockRenewLicenseAppUseCase.call(any()));
          },
        );

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'does nothing when state is Failure',
          build: () {
            return cubit;
          },
          seed: () => const RenewLicenseAppCubitFailure(errorMessage: 'Error'),
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockRenewLicenseAppUseCase.call(any()));
          },
        );

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'does nothing when state is Success',
          build: () {
            return cubit;
          },
          seed: () {
            final loadedState = RenewLicenseAppCubitLoaded(
              renewLicenseEntity: tRenewLicenseEntity,
              canRenew: true,
              showLicenseInfoHistory: true,
            );
            return RenewLicenseAppCubitSuccess(
              renewLicensePrevious: loadedState,
            );
          },
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockRenewLicenseAppUseCase.call(any()));
          },
        );

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'does nothing when state is Loaded but canRenew is false',
          build: () {
            return cubit;
          },
          seed: () => RenewLicenseAppCubitLoaded(
            renewLicenseEntity: tRenewLicenseEntity,
            canRenew: false,
            showLicenseInfoHistory: true,
            errorMessage: 'Some error',
          ),
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [],
          verify: (_) {
            verifyNever(() => mockRenewLicenseAppUseCase.call(any()));
          },
        );

        blocTest<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
          'does not renew when licenseID is null in Loaded state with canRenew=true',
          build: () => cubit,
          seed: () {
            final entityWithNullId = RenewLicenseEntity(
              LicenseEntity(
                licenseID: null,
                applicationId: tLicenseEntity.applicationId,
                driverId: tLicenseEntity.driverId,
                licenseClass: tLicenseEntity.licenseClass,
                issueDate: tLicenseEntity.issueDate,
                expirationDate: tLicenseEntity.expirationDate,
                notes: tLicenseEntity.notes,
                paidFees: tLicenseEntity.paidFees,
                isActive: tLicenseEntity.isActive,
                issueReason: tLicenseEntity.issueReason,
                createdByUserId: tLicenseEntity.createdByUserId,
              ),
              tLicenseClassEntity,
              50.0,
              tLoginEntity,
            );
            return RenewLicenseAppCubitLoaded(
              renewLicenseEntity: entityWithNullId,
              canRenew: true,
              showLicenseInfoHistory: true,
              errorMessage: null,
            );
          },
          act: (cubit) => cubit.renewLicense(tNotes),
          expect: () => [isA<RenewLicenseAppCubitLoading>()],
          verify: (_) {
            verifyNever(() => mockRenewLicenseAppUseCase.call(any()));
          },
        );
      });
    });
  });
}
