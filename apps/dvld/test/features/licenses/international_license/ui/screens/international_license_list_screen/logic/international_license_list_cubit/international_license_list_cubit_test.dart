import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_all_international_licenses_use_case.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/logic/international_license_list_cubit/international_license_list_cubit.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/widgets/international_license_list_enums.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllInternationalLicensesUseCase extends Mock
    implements GetAllInternationalLicensesUseCase {}

void main() {
  late MockGetAllInternationalLicensesUseCase
  mockGetAllInternationalLicensesUseCase;
  late List<InternationalLicenseEntity> dummyEntries;

  setUp(() {
    mockGetAllInternationalLicensesUseCase =
        MockGetAllInternationalLicensesUseCase();
    dummyEntries = [
      InternationalLicenseEntity(
        internationalLicenseId: 1,
        applicationId: 10,
        driverId: 5,
        issuedUsingLocalLicenseId: 100,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        createdByUserID: 1,
      ),
      InternationalLicenseEntity(
        internationalLicenseId: 2,
        applicationId: 20,
        driverId: 65,
        issuedUsingLocalLicenseId: 200,
        issueDate: DateTime(2024, 2, 1),
        expirationDate: DateTime(2034, 2, 1),
        isActive: false,
        createdByUserID: 1,
      ),
    ];
  });

  InternationalLicenseListCubit buildCubit() =>
      InternationalLicenseListCubit(mockGetAllInternationalLicensesUseCase);

  group('InternationalLicenseListCubit', () {
    group('Initial State', () {
      test('initial state is InternationalLicenseListCubitInitial', () {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        expect(cubit.state, isA<InternationalLicenseListCubitInitial>());
      });
    });

    group('getAllInternationalLicenses', () {
      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'emits [Loading, Loaded] when use case succeeds with data',
        build: () {
          when(
            () => mockGetAllInternationalLicensesUseCase.call(),
          ).thenAnswer((_) async => Right(dummyEntries));
          return buildCubit();
        },
        act: (cubit) => cubit.getAllInternationalLicenses(),
        expect: () => [
          InternationalLicenseListCubitLoading(),
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: dummyEntries,
            filterColumn: InternationalLicenseListFilterColumn.none,
          ),
        ],
        verify: (cubit) {
          final state = cubit.state as InternationalLicenseListCubitLoaded;
          expect(state.recordsCount, equals(2));
          verify(() => mockGetAllInternationalLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllInternationalLicensesUseCase);
        },
      );

      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'emits [Loading, Loaded] when use case succeeds with empty list',
        build: () {
          when(
            () => mockGetAllInternationalLicensesUseCase.call(),
          ).thenAnswer((_) async => const Right([]));
          return buildCubit();
        },
        act: (cubit) => cubit.getAllInternationalLicenses(),
        expect: () => [
          InternationalLicenseListCubitLoading(),
          const InternationalLicenseListCubitLoaded(
            allEntries: [],
            filtered: [],
            filterColumn: InternationalLicenseListFilterColumn.none,
          ),
        ],
        verify: (cubit) {
          final state = cubit.state as InternationalLicenseListCubitLoaded;
          expect(state.recordsCount, equals(0));
          verify(() => mockGetAllInternationalLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllInternationalLicensesUseCase);
        },
      );

      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockGetAllInternationalLicensesUseCase.call()).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Database error')),
          );
          return buildCubit();
        },
        act: (cubit) => cubit.getAllInternationalLicenses(),
        expect: () => [
          InternationalLicenseListCubitLoading(),
          isA<InternationalLicenseListCubitFailure>().having(
            (s) => s.message,
            'message',
            'Database error',
          ),
        ],
        verify: (_) {
          verify(() => mockGetAllInternationalLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllInternationalLicensesUseCase);
        },
      );
    });

    group('refresh', () {
      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'calls getAllInternationalLicenses and emits [Loading, Loaded]',
        build: () {
          when(
            () => mockGetAllInternationalLicensesUseCase.call(),
          ).thenAnswer((_) async => Right(dummyEntries));
          return buildCubit();
        },
        act: (cubit) => cubit.refresh(),
        expect: () => [
          InternationalLicenseListCubitLoading(),
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: dummyEntries,
            filterColumn: InternationalLicenseListFilterColumn.none,
          ),
        ],
        verify: (_) {
          verify(() => mockGetAllInternationalLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllInternationalLicensesUseCase);
        },
      );
    });

    group('changeColumn', () {
      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'does nothing when state is not Loaded',
        build: buildCubit,
        act: (cubit) =>
            cubit.changeColumn(InternationalLicenseListFilterColumn.driverId),
        expect: () => <InternationalLicenseListCubitState>[],
      );

      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'updates filterColumn and resets textValue and filtered list',
        build: buildCubit,
        seed: () => InternationalLicenseListCubitLoaded(
          allEntries: dummyEntries,
          filtered: [dummyEntries.first],
          filterColumn: InternationalLicenseListFilterColumn.driverId,
          textValue: '5',
        ),
        act: (cubit) => cubit.changeColumn(
          InternationalLicenseListFilterColumn.internationalId,
        ),
        expect: () => [
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: dummyEntries,
            filterColumn: InternationalLicenseListFilterColumn.internationalId,
            textValue: '',
          ),
        ],
      );

      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'sets boolValue to true and filters active entries when switching to isActive column',
        build: buildCubit,
        seed: () => InternationalLicenseListCubitLoaded(
          allEntries: dummyEntries,
          filtered: dummyEntries,
          filterColumn: InternationalLicenseListFilterColumn.none,
        ),
        act: (cubit) =>
            cubit.changeColumn(InternationalLicenseListFilterColumn.isActive),
        expect: () => [
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: dummyEntries,
            filterColumn: InternationalLicenseListFilterColumn.isActive,
            textValue: '',
            boolValue: true,
          ),
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: [dummyEntries.first],
            filterColumn: InternationalLicenseListFilterColumn.isActive,
            textValue: '',
            boolValue: true,
          ),
        ],
      );
    });

    group('changeBoolValue', () {
      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'does nothing when state is not Loaded',
        build: buildCubit,
        act: (cubit) => cubit.changeBoolValue(true),
        expect: () => <InternationalLicenseListCubitState>[],
      );

      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'updates boolValue to true and filters active entries',
        build: buildCubit,
        seed: () => InternationalLicenseListCubitLoaded(
          allEntries: dummyEntries,
          filtered: [dummyEntries.last],
          filterColumn: InternationalLicenseListFilterColumn.isActive,
          boolValue: false,
        ),
        act: (cubit) => cubit.changeBoolValue(true),
        expect: () => [
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: [dummyEntries.last],
            filterColumn: InternationalLicenseListFilterColumn.isActive,
            boolValue: true,
          ),
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: [dummyEntries.first],
            filterColumn: InternationalLicenseListFilterColumn.isActive,
            boolValue: true,
          ),
        ],
      );

      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'updates boolValue to false and filters inactive entries',
        build: buildCubit,
        seed: () => InternationalLicenseListCubitLoaded(
          allEntries: dummyEntries,
          filtered: [dummyEntries.first],
          filterColumn: InternationalLicenseListFilterColumn.isActive,
          boolValue: true,
        ),
        act: (cubit) => cubit.changeBoolValue(false),
        expect: () => [
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: [dummyEntries.first],
            filterColumn: InternationalLicenseListFilterColumn.isActive,
            boolValue: false,
          ),
          InternationalLicenseListCubitLoaded(
            allEntries: dummyEntries,
            filtered: [dummyEntries.last],
            filterColumn: InternationalLicenseListFilterColumn.isActive,
            boolValue: false,
          ),
        ],
      );
    });

    group('changeTextValue and debounced filtering', () {
      blocTest<
        InternationalLicenseListCubit,
        InternationalLicenseListCubitState
      >(
        'does nothing when state is not Loaded',
        build: buildCubit,
        act: (cubit) => cubit.changeTextValue('1'),
        expect: () => <InternationalLicenseListCubitState>[],
      );

      test(
        'emits textValue immediately and filters by internationalId, applicationId, driverId, and licenseId after 300ms debounce',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllInternationalLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(dummyEntries));

            final cubit = buildCubit();
            cubit.getAllInternationalLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(
              InternationalLicenseListFilterColumn.internationalId,
            );
            cubit.changeTextValue('2');
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).textValue,
              equals('2'),
            );
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).filtered,
              equals(dummyEntries),
            );
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).filtered,
              equals([dummyEntries.last]),
            );

            cubit.changeColumn(
              InternationalLicenseListFilterColumn.applicationId,
            );
            cubit.changeTextValue('10');
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).filtered,
              equals([dummyEntries.first]),
            );

            cubit.changeColumn(InternationalLicenseListFilterColumn.driverId);
            cubit.changeTextValue('65');
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).filtered,
              equals([dummyEntries.last]),
            );

            cubit.changeColumn(InternationalLicenseListFilterColumn.licenseId);
            cubit.changeTextValue('100');
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).filtered,
              equals([dummyEntries.first]),
            );

            cubit.close();
          });
        },
      );

      test(
        'close cancels pending debounce timer without emitting after close',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllInternationalLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(dummyEntries));

            final cubit = buildCubit();
            cubit.getAllInternationalLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(
              InternationalLicenseListFilterColumn.internationalId,
            );
            cubit.changeTextValue('2');
            cubit.close();

            async.elapse(const Duration(milliseconds: 350));
            expect(cubit.isClosed, isTrue);
            expect(
              (cubit.state as InternationalLicenseListCubitLoaded).filtered,
              equals(dummyEntries),
            );
          });
        },
      );
    });
  });
}
