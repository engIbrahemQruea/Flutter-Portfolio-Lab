import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/logic/driver_license_info_with_filter_cubit/driver_license_info_with_filter_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFetchLicenseDetailsInfoByIdUseCase extends Mock implements FetchLicenseDetailsInfoByIdUseCase {}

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

  late FetchLicenseDetailsInfoByIdUseCase mockFetchUseCase;
  late DriverLicenseInfoWithFilterCubit cubit;

  setUp(() {
    mockFetchUseCase = MockFetchLicenseDetailsInfoByIdUseCase();
    cubit = DriverLicenseInfoWithFilterCubit(mockFetchUseCase);
  });

  tearDown(() {
    cubit.close();
  });

  group('DriverLicenseInfoWithFilterCubit', () {
    group('Initial State', () {
      test('initial state is DriverLicenseInfoWithFilterCubitInitial', () {
        expect(cubit.state, isA<DriverLicenseInfoWithFilterCubitInitial>());
      });
    });

    group('findLicenseDetailsInfoById', () {
      blocTest<DriverLicenseInfoWithFilterCubit, DriverLicenseInfoWithFilterCubitState>(
        'emits [Loading, Failure] when licenseId is 0',
        build: () => cubit,
        act: (cubit) => cubit.findLicenseDetailsInfoById(licenseId: 0),
        expect: () => [
          isA<DriverLicenseInfoWithFilterCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'License not found',
          ),
        ],
      );

      blocTest<DriverLicenseInfoWithFilterCubit, DriverLicenseInfoWithFilterCubitState>(
        'emits [Loading, Loaded] when use case succeeds',
        build: () {
          when(() => mockFetchUseCase.call(1))
              .thenAnswer((_) async => Right<Failure, LicenseDetailsEntity>(LicenseDetailsEntity(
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
              )));
          return cubit;
        },
        act: (cubit) => cubit.findLicenseDetailsInfoById(licenseId: 1),
        expect: () => [
          isA<DriverLicenseInfoWithFilterCubitLoading>(),
          isA<DriverLicenseInfoWithFilterCubitLoaded>()
            .having((s) => s.licenseId, 'licenseId', 1)
            .having((s) => s.licenseInfoDetails.licenseID, 'licenseInfoDetails.licenseID', 1),
        ],
      );

      blocTest<DriverLicenseInfoWithFilterCubit, DriverLicenseInfoWithFilterCubitState>(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockFetchUseCase.call(1))
              .thenAnswer((_) async => const Left<Failure, LicenseDetailsEntity>(LocalDatabaseFailure('Database error')));
          return cubit;
        },
        act: (cubit) => cubit.findLicenseDetailsInfoById(licenseId: 1),
        expect: () => [
          isA<DriverLicenseInfoWithFilterCubitLoading>(),
          isA<DriverLicenseInfoWithFilterCubitFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Database error',
          ),
        ],
      );
    });
  });
}