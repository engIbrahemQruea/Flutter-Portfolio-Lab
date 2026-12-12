import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/replace_license_entity.dart';
import 'package:dvld/features/applications/replace_license/domain/use_cases/create_replace_license_use_case.dart';
import 'package:dvld/features/applications/replace_license/domain/use_cases/init_replace_license_use_case.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInitReplaceLicenseUseCase extends Mock
    implements InitReplaceLicenseUseCase {}

class MockCreateReplaceLicenseUseCase extends Mock
    implements CreateReplaceLicenseUseCase {}

class MockGetApplicationTypesInfoByIDUseCase extends Mock
    implements GetApplicationTypesInfoByIDUseCase {}

Future<void> waitForState(
  ReplaceLicenseCubit cubit,
  bool Function(ReplaceLicenseCubitState) matcher, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final completer = Completer<void>();
  late StreamSubscription<ReplaceLicenseCubitState> subscription;

  subscription = cubit.stream.listen((state) {
    if (matcher(state)) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  });

  if (matcher(cubit.state)) {
    if (!completer.isCompleted) {
      completer.complete();
    }
  }

  await completer.future.timeout(timeout);
  await subscription.cancel();
}

Future<void> waitForInitialInit(ReplaceLicenseCubit cubit) async {
  await waitForState(cubit, (state) => state is ReplaceLicenseCubitNotLoaded);
}

void main() {
  group('ReplaceLicenseCubit', () {
    late MockInitReplaceLicenseUseCase mockInitReplaceLicenseUseCase;
    late MockCreateReplaceLicenseUseCase mockCreateReplaceLicenseUseCase;
    late MockGetApplicationTypesInfoByIDUseCase
    mockGetApplicationTypesInfoByIDUseCase;

    const tReason = IssueReason.replacementForDamaged;
    const tOldLicenseId = 123;
    const tApplicationFees = 50.0;

    final tApplicationTypeEntity = ApplicationTypeEntity(
      applicationTypeId: 1,
      applicationTypeTitle: 'Replacement for Damaged',
      applicationTypeFees: tApplicationFees,
    );

    final tIssueDate = DateTime(2020, 1, 1);
    final tExpirationDate = DateTime(2025, 1, 1);
    final tLicenseIssueDate = DateTime(2020, 1, 15);
    final tLicenseExpirationDate = DateTime(2025, 1, 15);

    final tLicenseEntity = LicenseEntity(
      licenseID: tOldLicenseId,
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

    const tLoginEntity = LoginEntity(
      userId: 42,
      personId: 50,
      userName: 'test_user',
      password: 'password123',
      isActive: true,
    );

    final tReplaceLicenseEntity = ReplaceLicenseEntity(
      licenseEntity: tLicenseEntity,
      loginEntity: tLoginEntity,
    );

    const tReplaceLicenseResult = (applicationId: 456, newLicenseId: 789);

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
      registerFallbackValue((
        oldLicenseId: 0,
        reason: IssueReason.firstTime,
        createdByUserId: 0,
        applicationFee: 0.0,
      ));
    });

    ReplaceLicenseCubit createCubit() {
      return ReplaceLicenseCubit(
        mockInitReplaceLicenseUseCase,
        mockCreateReplaceLicenseUseCase,
        mockGetApplicationTypesInfoByIDUseCase,
      );
    }

    void setupDefaultMocks() {
      when(
        () => mockGetApplicationTypesInfoByIDUseCase.call(
          tReason.applicationType.value,
        ),
      ).thenAnswer((_) async => Right(tApplicationTypeEntity));
    }

    group('Initial State', () {
      test('starts with ReplaceLicenseCubitNotLoaded after init()', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        expect(cubit.state, isA<ReplaceLicenseCubitNotLoaded>());
        final notLoadedState = cubit.state as ReplaceLicenseCubitNotLoaded;
        expect(notLoadedState.selectedReason, equals(tReason));
        expect(notLoadedState.applicationFees, equals(tApplicationFees));

        cubit.close();
      });
    });

    group('changeReason', () {
      test(
        'emits Failure when getApplicationTypesInfoByIDUseCase returns failure',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          const tFailure = LocalDatabaseFailure('Failed to get fees');
          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              IssueReason.replacementForLost.applicationType.value,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          await cubit.changeReason(IssueReason.replacementForLost);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'Failed to get fees',
            ),
          );

          cubit.close();
        },
      );

      test(
        'emits NotLoaded with new reason and fees when starting from NotLoaded',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          final tNewFees = 75.0;
          final newApplicationTypeEntity = ApplicationTypeEntity(
            applicationTypeId: 2,
            applicationTypeTitle: 'Replacement for Lost',
            applicationTypeFees: tNewFees,
          );
          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              IssueReason.replacementForLost.applicationType.value,
            ),
          ).thenAnswer((_) async => Right(newApplicationTypeEntity));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          await cubit.changeReason(IssueReason.replacementForLost);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitNotLoaded>()
                .having(
                  (s) => s.selectedReason,
                  'selectedReason',
                  IssueReason.replacementForLost,
                )
                .having((s) => s.applicationFees, 'applicationFees', tNewFees),
          );

          cubit.close();
        },
      );

      test(
        'emits Loaded with updated reason and fees when starting from Loaded',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          final tNewFees = 75.0;
          final newApplicationTypeEntity = ApplicationTypeEntity(
            applicationTypeId: 2,
            applicationTypeTitle: 'Replacement for Lost',
            applicationTypeFees: tNewFees,
          );
          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              IssueReason.replacementForLost.applicationType.value,
            ),
          ).thenAnswer((_) async => Right(newApplicationTypeEntity));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // First load the license
          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );

          await cubit.changeReason(IssueReason.replacementForLost);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitLoaded>()
                .having(
                  (s) => s.selectedReason,
                  'selectedReason',
                  IssueReason.replacementForLost,
                )
                .having((s) => s.applicationFees, 'applicationFees', tNewFees)
                .having((s) => s.canReplace, 'canReplace', true)
                .having((s) => s.showLicenseInfo, 'showLicenseInfo', true)
                .having(
                  (s) => s.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                ),
          );

          cubit.close();
        },
      );

      test(
        'emits Failure when getApplicationTypesInfoByIDUseCase returns failure from Loaded state',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          const tFailure = LocalDatabaseFailure('Failed to get fees');
          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              IssueReason.replacementForLost.applicationType.value,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // First load the license
          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );

          await cubit.changeReason(IssueReason.replacementForLost);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'Failed to get fees',
            ),
          );

          cubit.close();
        },
      );
    });

    group('initReplaceLicense', () {
      test('does nothing when state is Initial', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        final cubit = createCubit();
        // Don't wait for initial init, call immediately while state is Initial
        await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);

        // Should still be in NotLoaded state (initReplaceLicense returns early for Initial)
        expect(cubit.state, isA<ReplaceLicenseCubitNotLoaded>());
        cubit.close();
      });

      test(
        'emits Loading then Loaded with canReplace=true when license is active',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitLoaded>()
                .having(
                  (s) => s.replaceLicenseEntity,
                  'replaceLicenseEntity',
                  tReplaceLicenseEntity,
                )
                .having(
                  (s) => s.applicationFees,
                  'applicationFees',
                  tApplicationFees,
                )
                .having((s) => s.canReplace, 'canReplace', true)
                .having((s) => s.showLicenseInfo, 'showLicenseInfo', true)
                .having(
                  (s) => s.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                )
                .having((s) => s.selectedReason, 'selectedReason', tReason)
                .having((s) => s.errorMessage, 'errorMessage', null),
          );

          cubit.close();
        },
      );

      test(
        'emits Loading then Loaded with canReplace=false when license is not active',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          final inactiveLicenseEntity = tReplaceLicenseEntity.copyWith(
            licenseEntity: tLicenseEntity.copyWith(isActive: false),
          );
          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(inactiveLicenseEntity));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitLoaded>()
                .having((s) => s.canReplace, 'canReplace', false)
                .having((s) => s.showLicenseInfo, 'showLicenseInfo', false)
                .having(
                  (s) => s.showLicenseInfoHistory,
                  'showLicenseInfoHistory',
                  true,
                )
                .having(
                  (s) => s.errorMessage,
                  'errorMessage',
                  ' Selected License is not Not Active, choose an active license.',
                ),
          );

          cubit.close();
        },
      );

      test(
        'emits Failure when initReplaceLicenseUseCase returns failure',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          const tFailure = NotFoundFailure('License not found');
          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'License not found',
            ),
          );

          cubit.close();
        },
      );

      test('emits Failure with different failure types', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        const tFailure = LocalDatabaseFailure('Database error');
        when(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).thenAnswer((_) async => const Left(tFailure));

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);

        expect(
          cubit.state,
          isA<ReplaceLicenseCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Database error',
          ),
        );

        cubit.close();
      });

      test('calls initReplaceLicenseUseCase with correct parameters', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        when(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);

        verify(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).called(1);

        cubit.close();
      });
    });

    group('issueReplacement', () {
      test('does nothing when state is not Loaded', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        when(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        // State is NotLoaded, issueReplacement should return early
        await cubit.issueReplacement();

        expect(cubit.state, isA<ReplaceLicenseCubitNotLoaded>());
        cubit.close();
      });

      test(
        'does nothing when state is Loaded but canReplace is false',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // Load with inactive license (canReplace = false)
          final inactiveLicenseEntity = tReplaceLicenseEntity.copyWith(
            licenseEntity: tLicenseEntity.copyWith(isActive: false),
          );
          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(inactiveLicenseEntity));

          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );

          final loadedState = cubit.state as ReplaceLicenseCubitLoaded;
          expect(loadedState.canReplace, isFalse);

          await cubit.issueReplacement();

          // Should still be in Loaded state with canReplace = false
          expect(cubit.state, isA<ReplaceLicenseCubitLoaded>());
          cubit.close();
        },
      );

      test(
        'emits Loading then Success when replacement is created successfully',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          when(
            () => mockCreateReplaceLicenseUseCase.call(any()),
          ).thenAnswer((_) async => const Right(tReplaceLicenseResult));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // First load the license
          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );

          await cubit.issueReplacement();

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitSuccess>()
                .having(
                  (s) => s.replaceLicenseResult,
                  'replaceLicenseResult',
                  tReplaceLicenseResult,
                )
                .having((s) => s.filterWidgetEnable, 'filterWidgetEnable', true)
                .having(
                  (s) => s.replaceLicensePrevious.canReplace,
                  'previous.canReplace',
                  true,
                )
                .having(
                  (s) => s.replaceLicensePrevious.showLicenseInfo,
                  'previous.showLicenseInfo',
                  true,
                ),
          );

          cubit.close();
        },
      );

      test(
        'emits Failure when createReplaceLicenseUseCase returns failure',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          const tFailure = DuplicateEntryFailure('Replacement already exists');
          when(
            () => mockCreateReplaceLicenseUseCase.call(any()),
          ).thenAnswer((_) async => const Left(tFailure));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // First load the license
          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );

          await cubit.issueReplacement();

          expect(
            cubit.state,
            isA<ReplaceLicenseCubitFailure>().having(
              (s) => s.errorMessage,
              'errorMessage',
              'Replacement already exists',
            ),
          );

          cubit.close();
        },
      );

      test('emits Failure with different failure types', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        when(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

        const tFailure = LocalDatabaseFailure('Database error');
        when(
          () => mockCreateReplaceLicenseUseCase.call(any()),
        ).thenAnswer((_) async => const Left(tFailure));

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        // First load the license
        await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
        await waitForState(
          cubit,
          (state) => state is ReplaceLicenseCubitLoaded,
        );

        await cubit.issueReplacement();

        expect(
          cubit.state,
          isA<ReplaceLicenseCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Database error',
          ),
        );

        cubit.close();
      });

      test(
        'calls createReplaceLicenseUseCase with correct parameters',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          when(
            () => mockCreateReplaceLicenseUseCase.call(any()),
          ).thenAnswer((_) async => const Right(tReplaceLicenseResult));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // First load the license
          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );

          await cubit.issueReplacement();

          final expectedParam = (
            oldLicenseId: tOldLicenseId,
            reason: tReason,
            createdByUserId: tLoginEntity.userId ?? 0,
            applicationFee: tApplicationFees,
          );
          verify(
            () => mockCreateReplaceLicenseUseCase.call(expectedParam),
          ).called(1);

          cubit.close();
        },
      );
    });

    group('State Transitions', () {
      test('NotLoaded -> Loaded -> Success', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        when(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

        when(
          () => mockCreateReplaceLicenseUseCase.call(any()),
        ).thenAnswer((_) async => const Right(tReplaceLicenseResult));

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
        expect(cubit.state, isA<ReplaceLicenseCubitLoaded>());

        await cubit.issueReplacement();
        expect(cubit.state, isA<ReplaceLicenseCubitSuccess>());

        cubit.close();
      });

      test('NotLoaded -> Failure (initReplaceLicense fails)', () async {
        mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
        mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
        mockGetApplicationTypesInfoByIDUseCase =
            MockGetApplicationTypesInfoByIDUseCase();
        setupDefaultMocks();

        const tFailure = NotFoundFailure('License not found');
        when(
          () => mockInitReplaceLicenseUseCase.call(
            oldLicenseId: tOldLicenseId,
            issueReason: tReason,
          ),
        ).thenAnswer((_) async => const Left(tFailure));

        final cubit = createCubit();
        await waitForInitialInit(cubit);

        await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
        expect(cubit.state, isA<ReplaceLicenseCubitFailure>());

        cubit.close();
      });

      test(
        'Loaded -> Failure (issueReplacement fails) -> NotLoaded (via changeReason)',
        () async {
          mockInitReplaceLicenseUseCase = MockInitReplaceLicenseUseCase();
          mockCreateReplaceLicenseUseCase = MockCreateReplaceLicenseUseCase();
          mockGetApplicationTypesInfoByIDUseCase =
              MockGetApplicationTypesInfoByIDUseCase();
          setupDefaultMocks();

          when(
            () => mockInitReplaceLicenseUseCase.call(
              oldLicenseId: tOldLicenseId,
              issueReason: tReason,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseEntity));

          const tFailure = LocalDatabaseFailure('Failed to create replacement');
          when(
            () => mockCreateReplaceLicenseUseCase.call(any()),
          ).thenAnswer((_) async => const Left(tFailure));

          final tNewFees = 75.0;
          final newApplicationTypeEntity = ApplicationTypeEntity(
            applicationTypeId: 2,
            applicationTypeTitle: 'Replacement for Lost',
            applicationTypeFees: tNewFees,
          );
          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              IssueReason.replacementForLost.applicationType.value,
            ),
          ).thenAnswer((_) async => Right(newApplicationTypeEntity));

          final cubit = createCubit();
          await waitForInitialInit(cubit);

          // First load the license
          await cubit.initReplaceLicense(oldLicenseId: tOldLicenseId);
          await waitForState(
            cubit,
            (state) => state is ReplaceLicenseCubitLoaded,
          );
          expect(cubit.state, isA<ReplaceLicenseCubitLoaded>());

          await cubit.issueReplacement();
          expect(cubit.state, isA<ReplaceLicenseCubitFailure>());

          await cubit.changeReason(IssueReason.replacementForLost);
          // changeReason from Failure state calls _selectReason which emits NotLoaded
          expect(cubit.state, isA<ReplaceLicenseCubitNotLoaded>());

          cubit.close();
        },
      );
    });
  });
}
