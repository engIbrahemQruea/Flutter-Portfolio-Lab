import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/add_detain_license_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/logic/detain_license_cubit/detain_license_cubit.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

class MockIsLicenseDetainedUseCase extends Mock
    implements IsLicenseDetainedUseCase {}

class MockAddDetainLicenseUseCase extends Mock
    implements AddDetainLicenseUseCase {}

void main() {
  late MockGetDataSharedPrefUseCase mockGetDataSharedPrefUseCase;
  late MockIsLicenseDetainedUseCase mockIsLicenseDetainedUseCase;
  late MockAddDetainLicenseUseCase mockAddDetainLicenseUseCase;
  late LoginEntity tLoginEntity;

  setUpAll(() {
    registerFallbackValue(
      DetainLicensesEntity(
        licenseID: 0,
        fineFees: 0,
        detainDate: DateTime(2024),
        createdByUserID: 0,
      ),
    );
  });

  setUp(() {
    mockGetDataSharedPrefUseCase = MockGetDataSharedPrefUseCase();
    mockIsLicenseDetainedUseCase = MockIsLicenseDetainedUseCase();
    mockAddDetainLicenseUseCase = MockAddDetainLicenseUseCase();
    tLoginEntity = const LoginEntity(
      userId: 7,
      personId: 3,
      userName: 'admin',
      isActive: true,
      password: 'secret',
    );
  });

  DetainLicenseCubit buildCubit() => DetainLicenseCubit(
    mockGetDataSharedPrefUseCase,
    mockIsLicenseDetainedUseCase,
    mockAddDetainLicenseUseCase,
  );

  group('DetainLicenseCubit', () {
    group('Initial State', () {
      test('initial state should be DetainLicenseCubitInitial', () {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        expect(cubit.state, equals(DetainLicenseCubitInitial()));
      });
    });

    group('initialize', () {
      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits [Loading, DetainNoLicenseCubit] when logged-in user exists',
        build: () {
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);
          return buildCubit();
        },
        act: (cubit) async {
          cubit.initialize();
          await Future<void>.delayed(Duration.zero);
        },
        expect: () => [
          DetainLicenseCubitLoading(),
          isA<DetainNoLicenseCubit>()
              .having((s) => s.loginEntity, 'loginEntity', tLoginEntity)
              .having((s) => s.detainDate, 'detainDate', isNotNull),
        ],
        verify: (_) {
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
          verifyZeroInteractions(mockIsLicenseDetainedUseCase);
          verifyZeroInteractions(mockAddDetainLicenseUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits [Loading, Failure] when no logged-in user is stored',
        build: () {
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => null);
          return buildCubit();
        },
        act: (cubit) async {
          cubit.initialize();
          await Future<void>.delayed(Duration.zero);
        },
        expect: () => [
          DetainLicenseCubitLoading(),
          isA<DetainLicenseCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'User not logged in.',
          ),
        ],
        verify: (_) {
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
          verifyZeroInteractions(mockIsLicenseDetainedUseCase);
          verifyZeroInteractions(mockAddDetainLicenseUseCase);
        },
      );
    });

    group('onLicenseSelected', () {
      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits Failure when called before initialize caches a user session',
        build: buildCubit,
        act: (cubit) => cubit.onLicenseSelected(licenseId: 27),
        expect: () => [
          isA<DetainLicenseCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'User session not found. Please re-initialize.',
          ),
        ],
        verify: (_) {
          verifyZeroInteractions(mockIsLicenseDetainedUseCase);
          verifyZeroInteractions(mockAddDetainLicenseUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits DetainNoLicenseCubit when licenseId is 0 after a license was loaded',
        build: () {
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);
          when(
            () => mockIsLicenseDetainedUseCase.call(27),
          ).thenAnswer((_) async => const Right(false));
          return buildCubit();
        },
        act: (cubit) async {
          cubit.initialize();
          await Future<void>.delayed(Duration.zero);
          await cubit.onLicenseSelected(licenseId: 27);
          await cubit.onLicenseSelected(licenseId: 0);
        },
        skip: 3,
        expect: () => [
          isA<DetainNoLicenseCubit>()
              .having((s) => s.loginEntity, 'loginEntity', tLoginEntity)
              .having((s) => s.detainDate, 'detainDate', isNotNull),
        ],
        verify: (_) {
          verify(() => mockIsLicenseDetainedUseCase.call(27)).called(1);
          verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits Loaded with canDetain=true and null errorMessage when license is not detained',
        build: () {
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);
          when(
            () => mockIsLicenseDetainedUseCase.call(27),
          ).thenAnswer((_) async => const Right(false));
          return buildCubit();
        },
        act: (cubit) async {
          cubit.initialize();
          await Future<void>.delayed(Duration.zero);
          await cubit.onLicenseSelected(licenseId: 27);
        },
        skip: 2,
        expect: () => [
          isA<DetainLicenseCubitLoaded>()
              .having((s) => s.licenseID, 'licenseID', 27)
              .having((s) => s.canDetain, 'canDetain', isTrue)
              .having((s) => s.errorMessage, 'errorMessage', isNull)
              .having(
                (s) => s.detainNoLicenseCubit.loginEntity,
                'loginEntity',
                tLoginEntity,
              ),
        ],
        verify: (_) {
          verify(() => mockIsLicenseDetainedUseCase.call(27)).called(1);
          verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits Loaded with canDetain=false and errorMessage when license is already detained',
        build: () {
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);
          when(
            () => mockIsLicenseDetainedUseCase.call(27),
          ).thenAnswer((_) async => const Right(true));
          return buildCubit();
        },
        act: (cubit) async {
          cubit.initialize();
          await Future<void>.delayed(Duration.zero);
          await cubit.onLicenseSelected(licenseId: 27);
        },
        skip: 2,
        expect: () => [
          isA<DetainLicenseCubitLoaded>()
              .having((s) => s.licenseID, 'licenseID', 27)
              .having((s) => s.canDetain, 'canDetain', isFalse)
              .having(
                (s) => s.errorMessage,
                'errorMessage',
                'This license is already detained , choose another license.',
              ),
        ],
        verify: (_) {
          verify(() => mockIsLicenseDetainedUseCase.call(27)).called(1);
          verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits Failure when isLicenseDetainedUseCase returns Left(Failure)',
        build: () {
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);
          when(() => mockIsLicenseDetainedUseCase.call(27)).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Check failed')),
          );
          return buildCubit();
        },
        act: (cubit) async {
          cubit.initialize();
          await Future<void>.delayed(Duration.zero);
          await cubit.onLicenseSelected(licenseId: 27);
        },
        skip: 2,
        expect: () => [
          isA<DetainLicenseCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Check failed',
          ),
        ],
        verify: (_) {
          verify(() => mockIsLicenseDetainedUseCase.call(27)).called(1);
          verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
        },
      );
    });

    group('detainLicense', () {
      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'does nothing when state is not DetainLicenseCubitLoaded',
        build: buildCubit,
        act: (cubit) => cubit.detainLicense(150.0),
        expect: () => <DetainLicenseCubitState>[],
        verify: (_) {
          verifyZeroInteractions(mockAddDetainLicenseUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'does nothing when loaded state has canDetain=false',
        build: buildCubit,
        seed: () => DetainLicenseCubitLoaded(
          detainNoLicenseCubit: DetainNoLicenseCubit(tLoginEntity),
          licenseID: 27,
          canDetain: false,
          errorMessage: 'Already detained',
        ),
        act: (cubit) => cubit.detainLicense(150.0),
        expect: () => <DetainLicenseCubitState>[],
        verify: (_) {
          verifyZeroInteractions(mockAddDetainLicenseUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits [Processing, Success] and forwards DetainLicensesEntity when addDetainLicenseUseCase succeeds',
        build: () {
          when(
            () => mockAddDetainLicenseUseCase.call(any()),
          ).thenAnswer((_) async => const Right(99));
          return buildCubit();
        },
        seed: () => DetainLicenseCubitLoaded(
          detainNoLicenseCubit: DetainNoLicenseCubit(tLoginEntity),
          licenseID: 27,
          canDetain: true,
        ),
        act: (cubit) => cubit.detainLicense(150.5),
        expect: () => [
          isA<DetainLicenseCubitProcessing>().having(
            (s) => s.detainLicensePrevious.licenseID,
            'previous licenseID',
            27,
          ),
          isA<DetainLicenseCubitSuccess>()
              .having((s) => s.newDetainLicenseID, 'newDetainLicenseID', 99)
              .having(
                (s) => s.detainLicensePrevious.licenseID,
                'previous licenseID',
                27,
              ),
        ],
        verify: (_) {
          final captured = verify(
            () => mockAddDetainLicenseUseCase.call(captureAny()),
          ).captured.single as DetainLicensesEntity;
          expect(captured.detainLicenseID, isNull);
          expect(captured.licenseID, equals(27));
          expect(captured.fineFees, equals(150.5));
          expect(captured.createdByUserID, equals(tLoginEntity.userId));
          verifyNoMoreInteractions(mockAddDetainLicenseUseCase);
        },
      );

      blocTest<DetainLicenseCubit, DetainLicenseCubitState>(
        'emits [Processing, Failure] when addDetainLicenseUseCase returns Left(Failure)',
        build: () {
          when(() => mockAddDetainLicenseUseCase.call(any())).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Insert failed')),
          );
          return buildCubit();
        },
        seed: () => DetainLicenseCubitLoaded(
          detainNoLicenseCubit: DetainNoLicenseCubit(tLoginEntity),
          licenseID: 27,
          canDetain: true,
        ),
        act: (cubit) => cubit.detainLicense(150.5),
        expect: () => [
          isA<DetainLicenseCubitProcessing>(),
          isA<DetainLicenseCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Insert failed',
          ),
        ],
        verify: (_) {
          verify(() => mockAddDetainLicenseUseCase.call(any())).called(1);
          verifyNoMoreInteractions(mockAddDetainLicenseUseCase);
        },
      );
    });
  });
}
