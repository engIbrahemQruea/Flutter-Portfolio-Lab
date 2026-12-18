import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_driver_info_by_person_id_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/read_entity/local_license_history_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/get_both_info_licenses_local_and_international_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/logic/driver_licenses_history_control_cubit/driver_licenses_history_control_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetBothInfoUseCase extends Mock implements GetBothInfoLicensesLocalAndInternationalUseCase {}
class MockFetchDriverInfoUseCase extends Mock implements FetchDriverInfoByPersonIdUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(InternationalLicenseEntity(
      internationalLicenseId: 1,
      applicationId: 20,
      driverId: 5,
      issuedUsingLocalLicenseId: 1,
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      createdByUserID: 1,
    ));
    registerFallbackValue(LocalLicenseHistoryEntity(
      licenseEntity: LicenseEntity(
        licenseID: 1,
        applicationId: 10,
        driverId: 5,
        licenseClass: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 1,
      ),
      className: 'Class A',
    ));
  });

  late MockGetBothInfoUseCase mockGetBothInfo;
  late MockFetchDriverInfoUseCase mockFetchDriverInfo;
  late DriverLicensesHistoryControlCubit cubit;

  setUp(() {
    mockGetBothInfo = MockGetBothInfoUseCase();
    mockFetchDriverInfo = MockFetchDriverInfoUseCase();
    cubit = DriverLicensesHistoryControlCubit(
      mockGetBothInfo,
      mockFetchDriverInfo,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('DriverLicensesHistoryControlCubit', () {
    group('Initial State', () {
      test('initial state is DriverLicensesHistoryControlCubitInitial', () {
        expect(cubit.state, isA<DriverLicensesHistoryControlCubitInitial>());
      });
    });

    group('loadInfoByDriverId', () {
      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Loaded] when both license types have data',
        build: () {
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: 5))
              .thenAnswer((_) async => Right<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(
                (localLicenses: [
                  LocalLicenseHistoryEntity(
                    licenseEntity: LicenseEntity(
                      licenseID: 1,
                      applicationId: 10,
                      driverId: 5,
                      licenseClass: 1,
                      issueDate: DateTime(2024, 1, 1),
                      expirationDate: DateTime(2034, 1, 1),
                      paidFees: 100.0,
                      isActive: true,
                      issueReason: IssueReason.firstTime,
                      createdByUserId: 1,
                    ),
                    className: 'Class A',
                  ),
                ],
                internationalLicenses: [
                  InternationalLicenseEntity(
                    internationalLicenseId: 1,
                    applicationId: 20,
                    driverId: 5,
                    issuedUsingLocalLicenseId: 1,
                    issueDate: DateTime(2024, 1, 1),
                    expirationDate: DateTime(2034, 1, 1),
                    isActive: true,
                    createdByUserID: 1,
                  ),
                ]),
              ));
          return DriverLicensesHistoryControlCubit(
            mockUseCase,
            MockFetchDriverInfoUseCase(),
          );
        },
        act: (cubit) => cubit.loadInfoByDriverId(driverId: 5),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitLoaded>().having(
            (s) => s.localLicenses.length,
            'localLicenses.length',
            1,
          ).having(
            (s) => s.internationalLicenses.length,
            'internationalLicenses.length',
            1,
          ),
        ],
      );

      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Empty] when no licenses found',
        build: () {
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: 5))
              .thenAnswer((_) async => Right<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(
                (localLicenses: <LocalLicenseHistoryEntity>[], internationalLicenses: <InternationalLicenseEntity>[]),
              ));
          return DriverLicensesHistoryControlCubit(
            mockUseCase,
            MockFetchDriverInfoUseCase(),
          );
        },
        act: (cubit) => cubit.loadInfoByDriverId(driverId: 5),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitEmpty>().having(
            (s) => s.message,
            'message',
            'No licenses found for driver ID: 5.',
          ),
        ],
      );

      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Failure] when use case fails',
        build: () {
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: 5))
              .thenAnswer((_) async => const Left<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(LocalDatabaseFailure('Database error')));
          return DriverLicensesHistoryControlCubit(
            mockUseCase,
            MockFetchDriverInfoUseCase(),
          );
        },
        act: (cubit) => cubit.loadInfoByDriverId(driverId: 5),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitFailure>().having(
            (s) => s.failureMessage,
            'failureMessage',
            'Database error',
          ),
        ],
      );
    });

    group('loadInfoByPersonId', () {
      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Empty] when driver not found',
        build: () {
          final mockFetchDriverInfo = MockFetchDriverInfoUseCase();
          when(() => mockFetchDriverInfo.call(1))
              .thenAnswer((_) async => const Left<Failure, DriversEntity>(NotFoundFailure()));
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: any(named: 'driverId')))
              .thenAnswer((_) async => Right<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(
                (localLicenses: <LocalLicenseHistoryEntity>[], internationalLicenses: <InternationalLicenseEntity>[]),
              ));
          return DriverLicensesHistoryControlCubit(mockUseCase, mockFetchDriverInfo);
        },
        act: (cubit) => cubit.loadInfoByPersonId(personId: 1),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitEmpty>().having(
            (s) => s.message,
            'message',
            'No driver information found for the provided person ID 1.',
          ),
        ],
      );

      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Failure] when fetch driver info fails',
        build: () {
          final mockFetchDriverInfo = MockFetchDriverInfoUseCase();
          when(() => mockFetchDriverInfo.call(1))
              .thenAnswer((_) async => const Left<Failure, DriversEntity>(LocalDatabaseFailure('DB error')));
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: any(named: 'driverId')))
              .thenAnswer((_) async => Right<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(
                (localLicenses: <LocalLicenseHistoryEntity>[], internationalLicenses: <InternationalLicenseEntity>[]),
              ));
          return DriverLicensesHistoryControlCubit(mockUseCase, mockFetchDriverInfo);
        },
        act: (cubit) => cubit.loadInfoByPersonId(personId: 1),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitFailure>().having(
            (s) => s.failureMessage,
            'failureMessage',
            'DB error',
          ),
        ],
      );

      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Loaded] when personId resolves to driverId and licenses found',
        build: () {
          final mockFetchDriverInfo = MockFetchDriverInfoUseCase();
          when(() => mockFetchDriverInfo.call(1)).thenAnswer((_) async => Right<Failure, DriversEntity>(DriversEntity(
            driverID: 5,
            personID: 1,
            createdByUserID: 1,
            createdDate: DateTime(2024, 1, 1),
          )));
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: 5)).thenAnswer((_) async => Right<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(
            (localLicenses: [
              LocalLicenseHistoryEntity(
                licenseEntity: LicenseEntity(
                  licenseID: 1,
                  applicationId: 10,
                  driverId: 5,
                  licenseClass: 1,
                  issueDate: DateTime(2024, 1, 1),
                  expirationDate: DateTime(2034, 1, 1),
                  paidFees: 100.0,
                  isActive: true,
                  issueReason: IssueReason.firstTime,
                  createdByUserId: 1,
                ),
                className: 'Class A',
              ),
            ], internationalLicenses: [
              InternationalLicenseEntity(
                internationalLicenseId: 1,
                applicationId: 20,
                driverId: 5,
                issuedUsingLocalLicenseId: 1,
                issueDate: DateTime(2024, 1, 1),
                expirationDate: DateTime(2034, 1, 1),
                isActive: true,
                createdByUserID: 1,
              ),
            ]),
          ));
          return DriverLicensesHistoryControlCubit(mockUseCase, mockFetchDriverInfo);
        },
        act: (cubit) => cubit.loadInfoByPersonId(personId: 1),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitLoaded>().having(
            (s) => s.localLicenses.length,
            'localLicenses.length',
            1,
          ).having(
            (s) => s.internationalLicenses.length,
            'internationalLicenses.length',
            1,
          ),
        ],
      );

      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Empty] when driver resolved but no licenses found',
        build: () {
          final mockFetchDriverInfo = MockFetchDriverInfoUseCase();
          when(() => mockFetchDriverInfo.call(1)).thenAnswer((_) async => Right<Failure, DriversEntity>(DriversEntity(
            driverID: 5,
            personID: 1,
            createdByUserID: 1,
            createdDate: DateTime(2024, 1, 1),
          )));
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: 5)).thenAnswer((_) async => Right<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(
            (localLicenses: <LocalLicenseHistoryEntity>[], internationalLicenses: <InternationalLicenseEntity>[]),
          ));
          return DriverLicensesHistoryControlCubit(mockUseCase, mockFetchDriverInfo);
        },
        act: (cubit) => cubit.loadInfoByPersonId(personId: 1),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitEmpty>().having(
            (s) => s.message,
            'message',
            'No licenses found for driver ID: 5.',
          ),
        ],
      );

      blocTest<DriverLicensesHistoryControlCubit, DriverLicensesHistoryControlCubitState>(
        'emits [Loading, Failure] when getBothInfo fails for personId',
        build: () {
          final mockFetchDriverInfo = MockFetchDriverInfoUseCase();
          when(() => mockFetchDriverInfo.call(1)).thenAnswer((_) async => Right<Failure, DriversEntity>(DriversEntity(
            driverID: 5,
            personID: 1,
            createdByUserID: 1,
            createdDate: DateTime(2024, 1, 1),
          )));
          final mockUseCase = MockGetBothInfoUseCase();
          when(() => mockUseCase.call(driverId: 5)).thenAnswer((_) async => const Left<Failure, ({List<LocalLicenseHistoryEntity> localLicenses, List<InternationalLicenseEntity> internationalLicenses})>(LocalDatabaseFailure('DB error')));
          return DriverLicensesHistoryControlCubit(mockUseCase, mockFetchDriverInfo);
        },
        act: (cubit) => cubit.loadInfoByPersonId(personId: 1),
        expect: () => [
          isA<DriverLicensesHistoryControlCubitLoading>(),
          isA<DriverLicensesHistoryControlCubitFailure>().having(
            (s) => s.failureMessage,
            'failureMessage',
            'DB error',
          ),
        ],
      );
    });

    group('clearState', () {
      test('emits Empty state with message', () {
        cubit.clearState();
        expect(cubit.state, isA<DriverLicensesHistoryControlCubitEmpty>());
        final state = cubit.state as DriverLicensesHistoryControlCubitEmpty;
        expect(state.message, equals('State cleared.'));
      });
    });
  });
}