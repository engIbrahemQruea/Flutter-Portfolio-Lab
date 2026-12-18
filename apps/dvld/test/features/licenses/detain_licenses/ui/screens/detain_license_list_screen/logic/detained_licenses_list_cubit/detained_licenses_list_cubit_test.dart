import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_item_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/get_all_detain_licenses_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/logic/detained_licenses_list_cubit/detained_licenses_list_cubit.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/widgets/detained_licenses_list_enums.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllDetainLicensesUseCase extends Mock
    implements GetAllDetainLicensesUseCase {}

void main() {
  late MockGetAllDetainLicensesUseCase mockGetAllDetainLicensesUseCase;
  late List<DetainLicenseItemEntity> tEntries;

  setUp(() {
    mockGetAllDetainLicensesUseCase = MockGetAllDetainLicensesUseCase();
    tEntries = [
      DetainLicenseItemEntity(
        detainID: 12,
        licenseID: 27,
        detainDate: DateTime(2023, 10, 10, 9, 17),
        isReleased: true,
        fineFees: 150.0,
        releaseDate: DateTime(2023, 10, 10, 9, 20),
        nationalNo: 'N1234',
        personID: 1,
        fullName: 'Omar Hassan',
        releaseApplicationID: 130,
      ),
      DetainLicenseItemEntity(
        detainID: 14,
        licenseID: 28,
        detainDate: DateTime(2023, 10, 10, 9, 23),
        isReleased: false,
        fineFees: 300.0,
        releaseDate: null,
        nationalNo: 'AB999',
        personID: 2,
        fullName: 'Ali Ahmad',
        releaseApplicationID: null,
      ),
    ];
  });

  group('DetainedLicensesListCubit', () {
    group('Initial State', () {
      test('initial state should be DetainedLicensesListCubitInitial', () {
        final cubit = DetainedLicensesListCubit(
          mockGetAllDetainLicensesUseCase,
        );
        addTearDown(cubit.close);

        expect(cubit.state, equals(DetainedLicensesListCubitInitial()));
      });
    });

    group('getAllDetainLicenses', () {
      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'emits [Loading, Loaded] with all entries when use case succeeds',
        build: () {
          when(
            () => mockGetAllDetainLicensesUseCase.call(),
          ).thenAnswer((_) async => Right(tEntries));
          return DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase);
        },
        act: (cubit) => cubit.getAllDetainLicenses(),
        expect: () => [
          DetainedLicensesListCubitLoading(),
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: tEntries,
            filterColumn: DetainedListFilterColumn.none,
          ),
        ],
        verify: (cubit) {
          final loadedState = cubit.state as DetainedLicensesListCubitLoaded;
          expect(loadedState.recordsCount, equals(2));
          expect(loadedState.textValue, isEmpty);
          expect(loadedState.boolValue, isNull);
          verify(() => mockGetAllDetainLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllDetainLicensesUseCase);
        },
      );

      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'emits [Loading, Loaded] with empty lists when use case returns empty list',
        build: () {
          when(
            () => mockGetAllDetainLicensesUseCase.call(),
          ).thenAnswer((_) async => const Right([]));
          return DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase);
        },
        act: (cubit) => cubit.getAllDetainLicenses(),
        expect: () => [
          DetainedLicensesListCubitLoading(),
          const DetainedLicensesListCubitLoaded(
            allEntries: [],
            filtered: [],
            filterColumn: DetainedListFilterColumn.none,
          ),
        ],
        verify: (cubit) {
          final loadedState = cubit.state as DetainedLicensesListCubitLoaded;
          expect(loadedState.recordsCount, equals(0));
          verify(() => mockGetAllDetainLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllDetainLicensesUseCase);
        },
      );

      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'emits [Loading, Failure] with preserved message when use case fails',
        build: () {
          when(() => mockGetAllDetainLicensesUseCase.call()).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Database error')),
          );
          return DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase);
        },
        act: (cubit) => cubit.getAllDetainLicenses(),
        expect: () => [
          DetainedLicensesListCubitLoading(),
          isA<DetainedLicensesListCubitFailure>().having(
            (s) => s.message,
            'message',
            'Database error',
          ),
        ],
        verify: (_) {
          verify(() => mockGetAllDetainLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllDetainLicensesUseCase);
        },
      );
    });

    group('refresh', () {
      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'reloads detain licenses and emits [Loading, Loaded]',
        build: () {
          when(
            () => mockGetAllDetainLicensesUseCase.call(),
          ).thenAnswer((_) async => Right(tEntries));
          return DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase);
        },
        act: (cubit) => cubit.refresh(),
        expect: () => [
          DetainedLicensesListCubitLoading(),
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: tEntries,
            filterColumn: DetainedListFilterColumn.none,
          ),
        ],
        verify: (_) {
          verify(() => mockGetAllDetainLicensesUseCase.call()).called(1);
          verifyNoMoreInteractions(mockGetAllDetainLicensesUseCase);
        },
      );
    });

    group('changeColumn', () {
      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'does nothing when state is not DetainedLicensesListCubitLoaded',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        act: (cubit) => cubit.changeColumn(DetainedListFilterColumn.detainId),
        expect: () => <DetainedLicensesListCubitState>[],
      );

      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'updates filterColumn to text column and resets textValue and filtered list',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        seed: () => DetainedLicensesListCubitLoaded(
          allEntries: tEntries,
          filtered: [tEntries.first],
          filterColumn: DetainedListFilterColumn.fullName,
          textValue: 'Omar',
        ),
        act: (cubit) => cubit.changeColumn(DetainedListFilterColumn.nationalNo),
        expect: () => [
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: tEntries,
            filterColumn: DetainedListFilterColumn.nationalNo,
            textValue: '',
          ),
        ],
      );

      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'sets boolValue to true and filters released entries when switching to isReleased column',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        seed: () => DetainedLicensesListCubitLoaded(
          allEntries: tEntries,
          filtered: tEntries,
          filterColumn: DetainedListFilterColumn.none,
        ),
        act: (cubit) => cubit.changeColumn(DetainedListFilterColumn.isReleased),
        expect: () => [
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: tEntries,
            filterColumn: DetainedListFilterColumn.isReleased,
            textValue: '',
            boolValue: true,
          ),
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: [tEntries.first],
            filterColumn: DetainedListFilterColumn.isReleased,
            textValue: '',
            boolValue: true,
          ),
        ],
      );
    });

    group('changeBoolValue', () {
      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'does nothing when state is not DetainedLicensesListCubitLoaded',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        act: (cubit) => cubit.changeBoolValue(false),
        expect: () => <DetainedLicensesListCubitState>[],
      );

      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'updates boolValue to false and filters unreleased entries',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        seed: () => DetainedLicensesListCubitLoaded(
          allEntries: tEntries,
          filtered: [tEntries.first],
          filterColumn: DetainedListFilterColumn.isReleased,
          boolValue: true,
        ),
        act: (cubit) => cubit.changeBoolValue(false),
        expect: () => [
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: [tEntries.first],
            filterColumn: DetainedListFilterColumn.isReleased,
            boolValue: false,
          ),
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: [tEntries.last],
            filterColumn: DetainedListFilterColumn.isReleased,
            boolValue: false,
          ),
        ],
      );

      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'updates boolValue to true and filters released entries',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        seed: () => DetainedLicensesListCubitLoaded(
          allEntries: tEntries,
          filtered: [tEntries.last],
          filterColumn: DetainedListFilterColumn.isReleased,
          boolValue: false,
        ),
        act: (cubit) => cubit.changeBoolValue(true),
        expect: () => [
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: [tEntries.last],
            filterColumn: DetainedListFilterColumn.isReleased,
            boolValue: true,
          ),
          DetainedLicensesListCubitLoaded(
            allEntries: tEntries,
            filtered: [tEntries.first],
            filterColumn: DetainedListFilterColumn.isReleased,
            boolValue: true,
          ),
        ],
      );
    });

    group('changeTextValue and debounced filtering', () {
      blocTest<DetainedLicensesListCubit, DetainedLicensesListCubitState>(
        'does nothing when state is not DetainedLicensesListCubitLoaded',
        build: () => DetainedLicensesListCubit(mockGetAllDetainLicensesUseCase),
        act: (cubit) => cubit.changeTextValue('Omar'),
        expect: () => <DetainedLicensesListCubitState>[],
      );

      test(
        'emits updated textValue immediately and filters by detainId after 300ms debounce',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllDetainLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(tEntries));

            final cubit = DetainedLicensesListCubit(
              mockGetAllDetainLicensesUseCase,
            );
            cubit.getAllDetainLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(DetainedListFilterColumn.detainId);
            cubit.changeTextValue('14');

            final immediateState =
                cubit.state as DetainedLicensesListCubitLoaded;
            expect(immediateState.textValue, equals('14'));
            expect(immediateState.filtered, equals(tEntries));

            async.elapse(const Duration(milliseconds: 299));
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).filtered,
              equals(tEntries),
            );

            async.elapse(const Duration(milliseconds: 1));
            final debouncedState =
                cubit.state as DetainedLicensesListCubitLoaded;
            expect(debouncedState.filtered, equals([tEntries.last]));

            cubit.close();
          });
        },
      );

      test(
        'filters case-insensitively by nationalNo (startsWith) and fullName (contains)',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllDetainLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(tEntries));

            final cubit = DetainedLicensesListCubit(
              mockGetAllDetainLicensesUseCase,
            );
            cubit.getAllDetainLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(DetainedListFilterColumn.nationalNo);
            cubit.changeTextValue('  n12 ');
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).filtered,
              equals([tEntries.first]),
            );

            cubit.changeColumn(DetainedListFilterColumn.fullName);
            cubit.changeTextValue('ahmad');
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).filtered,
              equals([tEntries.last]),
            );

            cubit.close();
          });
        },
      );

      test(
        'filters by releaseAppId handling null releaseApplicationID safely',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllDetainLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(tEntries));

            final cubit = DetainedLicensesListCubit(
              mockGetAllDetainLicensesUseCase,
            );
            cubit.getAllDetainLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(DetainedListFilterColumn.releaseAppId);
            cubit.changeTextValue('130');
            async.elapse(const Duration(milliseconds: 300));
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).filtered,
              equals([tEntries.first]),
            );

            cubit.close();
          });
        },
      );

      test(
        'cancels previous debounce timer on rapid text changes and returns all entries for whitespace query',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllDetainLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(tEntries));

            final cubit = DetainedLicensesListCubit(
              mockGetAllDetainLicensesUseCase,
            );
            cubit.getAllDetainLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(DetainedListFilterColumn.fullName);
            cubit.changeTextValue('Omar');
            async.elapse(const Duration(milliseconds: 200));

            cubit.changeTextValue('   ');
            async.elapse(const Duration(milliseconds: 299));
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).textValue,
              equals('   '),
            );

            async.elapse(const Duration(milliseconds: 1));
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).filtered,
              equals(tEntries),
            );

            cubit.close();
          });
        },
      );

      test(
        'close cancels active debounce timer without emitting after close',
        () {
          fakeAsync((async) {
            when(
              () => mockGetAllDetainLicensesUseCase.call(),
            ).thenAnswer((_) async => Right(tEntries));

            final cubit = DetainedLicensesListCubit(
              mockGetAllDetainLicensesUseCase,
            );
            cubit.getAllDetainLicenses();
            async.flushMicrotasks();

            cubit.changeColumn(DetainedListFilterColumn.fullName);
            cubit.changeTextValue('Omar');
            cubit.close();

            async.elapse(const Duration(milliseconds: 350));
            expect(cubit.isClosed, isTrue);
            expect(
              (cubit.state as DetainedLicensesListCubitLoaded).filtered,
              equals(tEntries),
            );
          });
        },
      );
    });
  });
}
