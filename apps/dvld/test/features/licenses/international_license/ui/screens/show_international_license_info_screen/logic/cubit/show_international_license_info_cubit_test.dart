import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/international_license_details_read_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_international_license_details_by_international_id_use_case.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/show_international_license_info_screen/logic/cubit/show_international_license_info_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetInternationalLicenseDetailsByInternationalIdUseCase extends Mock
    implements GetInternationalLicenseDetailsByInternationalIdUseCase {}

void main() {
  late GetInternationalLicenseDetailsByInternationalIdUseCase
  mockGetDetailsUseCase;
  late ShowInternationalLicenseInfoCubit cubit;

  late InternationalLicenseDetailsReadEntity dummyLicenseDetails;

  setUp(() {
    mockGetDetailsUseCase =
        MockGetInternationalLicenseDetailsByInternationalIdUseCase();
    cubit = ShowInternationalLicenseInfoCubit(mockGetDetailsUseCase);

    dummyLicenseDetails = InternationalLicenseDetailsReadEntity(
      internationalLicenseEntity: InternationalLicenseEntity(
        internationalLicenseId: 1,
        applicationId: 10,
        driverId: 5,
        issuedUsingLocalLicenseId: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        createdByUserID: 1,
      ),
      licenseDetailsEntity: LicenseDetailsEntity(
        licenseID: 1,
        className: 'Class A',
        nationalNo: '123456789',
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        notes: 'Test notes',
        issueReason: 1,
        driverID: 5,
        fullName: 'John Doe',
        gender: 1,
        dateOfBirth: DateTime(2000, 1, 1),
        imagePath: '/path/to/image.jpg',
        isDetained: false,
      ),
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('ShowInternationalLicenseInfoCubit', () {
    group('Initial State', () {
      test('initial state is ShowInternationalLicenseInfoCubitInitial', () {
        expect(cubit.state, isA<ShowInternationalLicenseInfoCubitInitial>());
      });
    });

    group('getInternationalLicenseDetailsByInternationalId', () {
      blocTest<
        ShowInternationalLicenseInfoCubit,
        ShowInternationalLicenseInfoCubitState
      >(
        'emits [Failure] and skips use case call when internationalLicenseId is 0',
        build: () => ShowInternationalLicenseInfoCubit(mockGetDetailsUseCase),
        act: (cubit) => cubit.getInternationalLicenseDetailsByInternationalId(
          internationalLicenseId: 0,
        ),
        expect: () => [
          const ShowInternationalLicenseInfoCubitFailure(
            message: 'international License ID is null ',
          ),
        ],
        verify: (_) {
          verifyZeroInteractions(mockGetDetailsUseCase);
        },
      );

      blocTest<
        ShowInternationalLicenseInfoCubit,
        ShowInternationalLicenseInfoCubitState
      >(
        'emits [Loading, Loaded] when use case succeeds',
        build: () {
          when(() => mockGetDetailsUseCase.call(1)).thenAnswer(
            (_) async => Right<Failure, InternationalLicenseDetailsReadEntity>(
              dummyLicenseDetails,
            ),
          );
          return ShowInternationalLicenseInfoCubit(mockGetDetailsUseCase);
        },
        act: (cubit) => cubit.getInternationalLicenseDetailsByInternationalId(
          internationalLicenseId: 1,
        ),
        expect: () => [
          ShowInternationalLicenseInfoCubitLoading(),
          ShowInternationalLicenseInfoCubitLoaded(
            internationalLicenseDetailsReadEntity: dummyLicenseDetails,
          ),
        ],
        verify: (_) {
          verify(() => mockGetDetailsUseCase.call(1)).called(1);
          verifyNoMoreInteractions(mockGetDetailsUseCase);
        },
      );

      blocTest<
        ShowInternationalLicenseInfoCubit,
        ShowInternationalLicenseInfoCubitState
      >(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockGetDetailsUseCase.call(1)).thenAnswer(
            (_) async =>
                const Left<Failure, InternationalLicenseDetailsReadEntity>(
                  LocalDatabaseFailure('Database error'),
                ),
          );
          return ShowInternationalLicenseInfoCubit(mockGetDetailsUseCase);
        },
        act: (cubit) => cubit.getInternationalLicenseDetailsByInternationalId(
          internationalLicenseId: 1,
        ),
        expect: () => [
          ShowInternationalLicenseInfoCubitLoading(),
          const ShowInternationalLicenseInfoCubitFailure(
            message: 'Database error',
          ),
        ],
        verify: (_) {
          verify(() => mockGetDetailsUseCase.call(1)).called(1);
          verifyNoMoreInteractions(mockGetDetailsUseCase);
        },
      );
    });
  });
}
