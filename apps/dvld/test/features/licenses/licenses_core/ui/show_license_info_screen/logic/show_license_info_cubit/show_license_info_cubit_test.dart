import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_id_by_local_app_id_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/ui/show_license_info_screen/logic/show_license_info_cubit/show_license_info_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFetchLicenseDetailsInfoByIdUseCase extends Mock implements FetchLicenseDetailsInfoByIdUseCase {}
class MockFetchLicenseIdByLocalAppIdUseCase extends Mock implements FetchLicenseIdByLocalAppIdUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(LicenseDetailsEntity(
      licenseID: 1,
      className: 'Class A',
      nationalNo: '123456789',
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      issueReason: 1,
      driverID: 1,
      fullName: 'John Doe',
      gender: 1,
      dateOfBirth: DateTime(2000, 1, 1),
    ));
  });

  late FetchLicenseDetailsInfoByIdUseCase mockFetchDetailsUseCase;
  late FetchLicenseIdByLocalAppIdUseCase mockFetchIdByLocalAppIdUseCase;
  late ShowLicenseInfoCubit cubit;

  late LicenseDetailsEntity dummyLicenseDetails;

  setUp(() {
    mockFetchDetailsUseCase = MockFetchLicenseDetailsInfoByIdUseCase();
    mockFetchIdByLocalAppIdUseCase = MockFetchLicenseIdByLocalAppIdUseCase();
    cubit = ShowLicenseInfoCubit(
      mockFetchDetailsUseCase,
      mockFetchIdByLocalAppIdUseCase,
    );

    dummyLicenseDetails = LicenseDetailsEntity(
      licenseID: 1,
      className: 'Class A',
      nationalNo: '123456789',
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      notes: 'Test notes',
      issueReason: 1,
      driverID: 1,
      fullName: 'John Doe',
      gender: 1,
      dateOfBirth: DateTime(2000, 1, 1),
      imagePath: '/path/to/image.jpg',
      isDetained: false,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('ShowLicenseInfoCubit', () {
    group('Initial State', () {
      test('initial state is ShowLicenseInfoCubitInitial', () {
        expect(cubit.state, isA<ShowLicenseInfoCubitInitial>());
      });
    });

    group('fetchLicenseDetailsInfoById', () {
      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading] when licenseId is 0 and localDLAppId is 0',
        build: () => cubit,
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 0, licenseId: 0),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
        ],
      );

      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading, Loaded] when licenseId provided and use case succeeds',
        build: () {
          when(() => mockFetchDetailsUseCase.call(1))
              .thenAnswer((_) async => Right<Failure, LicenseDetailsEntity>(dummyLicenseDetails));
          return cubit;
        },
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 0, licenseId: 1),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
          isA<ShowLicenseInfoCubitLoaded>().having(
            (s) => s.licenseDetailsEntity.licenseID,
            'licenseID',
            1,
          ),
        ],
      );

      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading, Failure] when licenseId provided but use case fails',
        build: () {
          when(() => mockFetchDetailsUseCase.call(1))
              .thenAnswer((_) async => const Left<Failure, LicenseDetailsEntity>(LocalDatabaseFailure('DB error')));
          return cubit;
        },
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 0, licenseId: 1),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
          isA<ShowLicenseInfoCubitFailure>().having(
            (s) => s.message,
            'message',
            'DB error',
          ),
        ],
      );

      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading, Failure] when licenseId is 0 and localDLAppId provided but fetchLicenseId fails',
        build: () {
          when(() => mockFetchIdByLocalAppIdUseCase.call(1))
              .thenAnswer((_) async => const Left<Failure, int>(LocalDatabaseFailure('App ID error')));
          return cubit;
        },
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 1, licenseId: 0),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
          isA<ShowLicenseInfoCubitFailure>().having(
            (s) => s.message,
            'message',
            'App ID error',
          ),
        ],
      );

      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading, Failure] when licenseId is 0 and fetchLicenseId returns null',
        build: () {
          when(() => mockFetchIdByLocalAppIdUseCase.call(1))
              .thenAnswer((_) async => const Right<Failure, int?>(null));
          return cubit;
        },
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 1, licenseId: 0),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
          isA<ShowLicenseInfoCubitFailure>().having(
            (s) => s.message,
            'message',
            'License not found',
          ),
        ],
      );

      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading, Loaded] when licenseId is 0, localDLAppId provided, fetchLicenseId succeeds, then fetchLicenseDetails succeeds',
        build: () {
          when(() => mockFetchIdByLocalAppIdUseCase.call(1))
              .thenAnswer((_) async => const Right<Failure, int>(5));
          when(() => mockFetchDetailsUseCase.call(5))
              .thenAnswer((_) async => Right<Failure, LicenseDetailsEntity>(LicenseDetailsEntity(
                licenseID: 5,
                className: 'Class A',
                nationalNo: '123456789',
                issueDate: DateTime(2024, 1, 1),
                expirationDate: DateTime(2034, 1, 1),
                isActive: true,
                notes: 'Test notes',
                issueReason: 1,
                driverID: 1,
                fullName: 'John Doe',
                gender: 1,
                dateOfBirth: DateTime(2000, 1, 1),
                imagePath: '/path/to/image.jpg',
                isDetained: false,
              )));
          return cubit;
        },
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 1, licenseId: 0),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
          isA<ShowLicenseInfoCubitLoaded>().having(
            (s) => s.licenseDetailsEntity.licenseID,
            'licenseID',
            5,
          ),
        ],
      );

      blocTest<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
        'emits [Loading, Failure] when licenseId is 0, localDLAppId provided, fetchLicenseId succeeds, but fetchLicenseDetails fails',
        build: () {
          when(() => mockFetchIdByLocalAppIdUseCase.call(1))
              .thenAnswer((_) async => const Right<Failure, int>(5));
          when(() => mockFetchDetailsUseCase.call(5))
              .thenAnswer((_) async => const Left<Failure, LicenseDetailsEntity>(LocalDatabaseFailure('DB error')));
          return cubit;
        },
        act: (cubit) => cubit.fetchLicenseDetailsInfoById(localDLAppId: 1, licenseId: 0),
        expect: () => [
          isA<ShowLicenseInfoCubitLoading>(),
          isA<ShowLicenseInfoCubitFailure>().having(
            (s) => s.message,
            'message',
            'DB error',
          ),
        ],
      );
    });
  });
}