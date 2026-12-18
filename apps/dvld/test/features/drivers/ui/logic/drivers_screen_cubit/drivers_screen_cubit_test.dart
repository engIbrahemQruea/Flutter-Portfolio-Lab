import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_all_drivers_use_case.dart';
import 'package:dvld/features/drivers/ui/logic/drivers_screen_cubit/drivers_screen_cubit.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/drivers_enum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFetchAllDriversUseCase extends Mock
    implements FetchAllDriversUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(<DriversItemEntity>[]);
  });

  late MockFetchAllDriversUseCase mockFetchAllDriversUseCase;
  late DriversScreenCubit cubit;

  final DateTime testDate1 = DateTime(2024, 1, 1);
  final DateTime testDate2 = DateTime(2024, 2, 1);
  final DateTime testDate3 = DateTime(2024, 1, 1);
  final DateTime testDate4 = DateTime(2024, 2, 1);

  setUp(() {
    mockFetchAllDriversUseCase = MockFetchAllDriversUseCase();
    cubit = DriversScreenCubit(mockFetchAllDriversUseCase);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('DriversScreenCubit', () {
    group('Initial State', () {
      test('initial state is DriversScreenCubitInitial', () {
        expect(cubit.state, isA<DriversScreenCubitInitial>());
      });
    });

    group('fetchAllDrivers', () {
      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'emits [Loading, Loaded] when use case succeeds with data',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => Right<Failure, List<DriversItemEntity>>([
              DriversItemEntity(
                driverID: 1,
                personID: 1,
                nationalNo: '123456789',
                fullName: 'John Doe',
                createdDate: testDate1,
                numberOfActiveLicenses: 2,
              ),
              DriversItemEntity(
                driverID: 2,
                personID: 2,
                nationalNo: '987654321',
                fullName: 'Jane Smith',
                createdDate: testDate2,
                numberOfActiveLicenses: 1,
              ),
            ]),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        act: (cubit) => cubit.fetchAllDrivers(),
        expect: () => [
          isA<DriversScreenCubitLoading>(),
          isA<DriversScreenCubitLoaded>()
              .having((s) => s.allDrivers.length, 'length', 2)
              .having((s) => s.filtered.length, 'filtered length', 2)
              .having(
                (s) => s.filterColumn,
                'filterColumn',
                DriverFilterColumn.none,
              )
              .having((s) => s.filterValue, 'filterValue', ''),
        ],
      );

      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'emits [Loading, Loaded] when use case succeeds with empty list',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => const Right<Failure, List<DriversItemEntity>>([]),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        act: (cubit) => cubit.fetchAllDrivers(),
        expect: () => [
          isA<DriversScreenCubitLoading>(),
          isA<DriversScreenCubitLoaded>()
              .having((s) => s.allDrivers.length, 'length', 0)
              .having((s) => s.filtered.length, 'filtered length', 0),
        ],
      );

      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => Left<Failure, List<DriversItemEntity>>(
              LocalDatabaseFailure('Database error'),
            ),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        act: (cubit) => cubit.fetchAllDrivers(),
        expect: () => [
          isA<DriversScreenCubitLoading>(),
          isA<DriversScreenCubitFailure>().having(
            (s) => s.errorMessage,
            'message',
            'Database error',
          ),
        ],
      );
    });

    group('onFilterChanged', () {
      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'updates filterColumn and filterValue, emits Loaded with new filter',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => Right<Failure, List<DriversItemEntity>>([
              DriversItemEntity(
                driverID: 1,
                personID: 1,
                nationalNo: '123456789',
                fullName: 'John Doe',
                createdDate: testDate1,
                numberOfActiveLicenses: 2,
              ),
              DriversItemEntity(
                driverID: 2,
                personID: 2,
                nationalNo: '987654321',
                fullName: 'Jane Smith',
                createdDate: testDate2,
                numberOfActiveLicenses: 1,
              ),
            ]),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        seed: () => DriversScreenCubitLoaded(
          allDrivers: [
            DriversItemEntity(
              driverID: 1,
              personID: 1,
              nationalNo: '123456789',
              fullName: 'John Doe',
              createdDate: testDate1,
              numberOfActiveLicenses: 2,
            ),
            DriversItemEntity(
              driverID: 2,
              personID: 2,
              nationalNo: '987654321',
              fullName: 'Jane Smith',
              createdDate: testDate2,
              numberOfActiveLicenses: 1,
            ),
          ],
          filtered: [
            DriversItemEntity(
              driverID: 1,
              personID: 1,
              nationalNo: '123456789',
              fullName: 'John Doe',
              createdDate: testDate1,
              numberOfActiveLicenses: 2,
            ),
            DriversItemEntity(
              driverID: 2,
              personID: 2,
              nationalNo: '987654321',
              fullName: 'Jane Smith',
              createdDate: testDate2,
              numberOfActiveLicenses: 1,
            ),
          ],
          filterColumn: DriverFilterColumn.none,
          filterValue: '',
        ),
        act: (cubit) => cubit.onFilterChanged(
          column: DriverFilterColumn.driverId,
          value: '1',
        ),
        expect: () => [
          isA<DriversScreenCubitLoaded>()
              .having(
                (s) => s.filterColumn,
                'filterColumn',
                DriverFilterColumn.driverId,
              )
              .having((s) => s.filterValue, 'filterValue', '1')
              .having((s) => s.filtered.length, 'filtered length', 2),
          isA<DriversScreenCubitLoaded>()
              .having(
                (s) => s.filterColumn,
                'filterColumn',
                DriverFilterColumn.driverId,
              )
              .having((s) => s.filterValue, 'filterValue', '1')
              .having((s) => s.filtered.length, 'filtered length', 1)
              .having(
                (s) => s.filtered.first.driverID,
                'first filtered driverID',
                1,
              ),
        ],
        wait: const Duration(milliseconds: 350),
      );

      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'does not filter when value is empty',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => Right<Failure, List<DriversItemEntity>>([
              DriversItemEntity(
                driverID: 1,
                personID: 1,
                nationalNo: '123456789',
                fullName: 'John Doe',
                createdDate: testDate1,
                numberOfActiveLicenses: 2,
              ),
            ]),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        seed: () => DriversScreenCubitLoaded(
          allDrivers: [
            DriversItemEntity(
              driverID: 1,
              personID: 1,
              nationalNo: '123456789',
              fullName: 'John Doe',
              createdDate: testDate1,
              numberOfActiveLicenses: 2,
            ),
          ],
          filtered: [
            DriversItemEntity(
              driverID: 1,
              personID: 1,
              nationalNo: '123456789',
              fullName: 'John Doe',
              createdDate: testDate1,
              numberOfActiveLicenses: 2,
            ),
          ],
          filterColumn: DriverFilterColumn.driverId,
          filterValue: '',
        ),
        act: (cubit) => cubit.onFilterChanged(value: ''),
        expect: () => [],
        wait: const Duration(milliseconds: 350),
      );

      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'filters by fullName case-insensitively',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => Right<Failure, List<DriversItemEntity>>([
              DriversItemEntity(
                driverID: 1,
                personID: 1,
                nationalNo: '123456789',
                fullName: 'John Doe',
                createdDate: testDate1,
                numberOfActiveLicenses: 2,
              ),
              DriversItemEntity(
                driverID: 2,
                personID: 2,
                nationalNo: '987654321',
                fullName: 'Jane Smith',
                createdDate: testDate2,
                numberOfActiveLicenses: 1,
              ),
            ]),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        seed: () => DriversScreenCubitLoaded(
          allDrivers: [
            DriversItemEntity(
              driverID: 1,
              personID: 1,
              nationalNo: '123456789',
              fullName: 'John Doe',
              createdDate: testDate1,
              numberOfActiveLicenses: 2,
            ),
            DriversItemEntity(
              driverID: 2,
              personID: 2,
              nationalNo: '987654321',
              fullName: 'Jane Smith',
              createdDate: testDate2,
              numberOfActiveLicenses: 1,
            ),
          ],
          filtered: [
            DriversItemEntity(
              driverID: 1,
              personID: 1,
              nationalNo: '123456789',
              fullName: 'John Doe',
              createdDate: testDate1,
              numberOfActiveLicenses: 2,
            ),
            DriversItemEntity(
              driverID: 2,
              personID: 2,
              nationalNo: '987654321',
              fullName: 'Jane Smith',
              createdDate: testDate2,
              numberOfActiveLicenses: 1,
            ),
          ],
          filterColumn: DriverFilterColumn.fullName,
          filterValue: '',
        ),
        act: (cubit) => cubit.onFilterChanged(
          column: DriverFilterColumn.fullName,
          value: 'john',
        ),
        expect: () => [
          isA<DriversScreenCubitLoaded>()
              .having((s) => s.filterValue, 'filterValue', 'john')
              .having((s) => s.filtered.length, 'filtered length', 2),
          isA<DriversScreenCubitLoaded>()
              .having((s) => s.filtered.length, 'filtered length', 1)
              .having(
                (s) => s.filtered.first.fullName,
                'first filtered fullName',
                'John Doe',
              ),
        ],
        wait: const Duration(milliseconds: 350),
      );
    });

    group('refresh', () {
      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'calls fetchAllDrivers',
        build: () {
          when(() => mockFetchAllDriversUseCase.call()).thenAnswer(
            (_) async => const Right<Failure, List<DriversItemEntity>>([]),
          );
          return DriversScreenCubit(mockFetchAllDriversUseCase);
        },
        act: (cubit) => cubit.refresh(),
        expect: () => [
          isA<DriversScreenCubitLoading>(),
          isA<DriversScreenCubitLoaded>(),
        ],
      );
    });

    group('close', () {
      blocTest<DriversScreenCubit, DriversScreenCubitState>(
        'cancels debounce on close',
        build: () => DriversScreenCubit(mockFetchAllDriversUseCase),
        act: (cubit) => cubit.close(),
        expect: () => [],
      );
    });
  });
}
