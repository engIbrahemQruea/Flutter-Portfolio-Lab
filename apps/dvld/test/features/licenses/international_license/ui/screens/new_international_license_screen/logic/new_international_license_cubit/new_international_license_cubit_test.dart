import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/new_international_license_read_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_active_international_license_id_by_driver_id_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_init_details_new_international_license_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/issue_international_license_use_case.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/new_international_license_screen/logic/new_international_license_cubit/new_international_license_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_info_by_license_id_use_case.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetInitDetailsNewInternationalLicenseUseCase extends Mock
    implements GetInitDetailsNewInternationalLicenseUseCase {}

class MockGetActiveInternationalLicenseIdByDriverIdUseCase extends Mock
    implements GetActiveInternationalLicenseIdByDriverIdUseCase {}

class MockFetchLicenseInfoByLicenseIdUseCase extends Mock
    implements FetchLicenseInfoByLicenseIdUseCase {}

class MockIssueInternationalLicenseUseCase extends Mock
    implements IssueInternationalLicenseUseCase {}

void main() {
  late MockGetInitDetailsNewInternationalLicenseUseCase mockGetInitDetails;
  late MockGetActiveInternationalLicenseIdByDriverIdUseCase
  mockGetActiveLicense;
  late MockFetchLicenseInfoByLicenseIdUseCase mockFetchLicenseInfo;
  late MockIssueInternationalLicenseUseCase mockIssueLicense;

  late NewInternationalLicenseReadEntity dummyReadEntity;

  setUp(() {
    mockGetInitDetails = MockGetInitDetailsNewInternationalLicenseUseCase();
    mockGetActiveLicense =
        MockGetActiveInternationalLicenseIdByDriverIdUseCase();
    mockFetchLicenseInfo = MockFetchLicenseInfoByLicenseIdUseCase();
    mockIssueLicense = MockIssueInternationalLicenseUseCase();

    dummyReadEntity = NewInternationalLicenseReadEntity(
      loginEntity: const LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'test_user',
        password: 'pass',
        isActive: true,
      ),
      applicationTypeEntity: const ApplicationTypeEntity(
        applicationTypeId: 6,
        applicationTypeTitle: 'New International License',
        applicationTypeFees: 51.0,
      ),
      applicationDate: DateTime(2024, 1, 1),
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2025, 1, 1),
    );
  });

  NewInternationalLicenseCubit buildCubit() => NewInternationalLicenseCubit(
    mockGetInitDetails,
    mockGetActiveLicense,
    mockFetchLicenseInfo,
    mockIssueLicense,
  );

  LicenseEntity createLicense({
    int licenseID = 1,
    int driverId = 10,
    int licenseClass = 3,
  }) {
    return LicenseEntity(
      licenseID: licenseID,
      applicationId: 100,
      driverId: driverId,
      licenseClass: licenseClass,
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      paidFees: 20.0,
      isActive: true,
      issueReason: IssueReason.firstTime,
      createdByUserId: 1,
    );
  }

  group('NewInternationalLicenseCubit', () {
    group('Initial State', () {
      test('initial state is NewInternationalLicenseCubitInitial', () {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        expect(cubit.state, isA<NewInternationalLicenseCubitInitial>());
      });
    });

    group('getInitDetails', () {
      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Empty] when use case succeeds',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          return buildCubit();
        },
        act: (cubit) => cubit.getInitDetails(),
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          NewInternationalLicenseCubitEmpty(
            newInternationalLicenseReadEntity: dummyReadEntity,
          ),
        ],
        verify: (_) {
          verify(() => mockGetInitDetails.call()).called(1);
          verifyNoMoreInteractions(mockGetInitDetails);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockGetInitDetails.call()).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Database error')),
          );
          return buildCubit();
        },
        act: (cubit) => cubit.getInitDetails(),
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          isA<NewInternationalLicenseCubitFailure>().having(
            (s) => s.message,
            'message',
            'Database error',
          ),
        ],
        verify: (_) {
          verify(() => mockGetInitDetails.call()).called(1);
          verifyNoMoreInteractions(mockGetInitDetails);
        },
      );
    });

    group('onSelectedLicenseID', () {
      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Failure] when fetchLicenseInfoByLicenseId fails',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(() => mockFetchLicenseInfo.call(1)).thenAnswer(
            (_) async => const Left(NotFoundFailure('License not found')),
          );
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
        },
        skip: 2,
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          isA<NewInternationalLicenseCubitFailure>().having(
            (s) => s.message,
            'message',
            'License not found',
          ),
        ],
        verify: (_) {
          verify(() => mockFetchLicenseInfo.call(1)).called(1);
          verifyZeroInteractions(mockGetActiveLicense);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Loaded(canIssue: false)] when license class is not 3',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(
            () => mockFetchLicenseInfo.call(1),
          ).thenAnswer((_) async => Right(createLicense(licenseClass: 1)));
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
        },
        skip: 2,
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          NewInternationalLicenseCubitLoaded(
            newInterLicePrevState: NewInternationalLicenseCubitEmpty(
              newInternationalLicenseReadEntity: dummyReadEntity,
            ),
            licenseId: 1,
            message:
                'Selected license must be Class 3. Select another license.',
            canIssue: false,
          ),
        ],
        verify: (_) {
          verify(() => mockFetchLicenseInfo.call(1)).called(1);
          verifyZeroInteractions(mockGetActiveLicense);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Failure] when checking active international license fails',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(
            () => mockFetchLicenseInfo.call(1),
          ).thenAnswer((_) async => Right(createLicense(driverId: 10)));
          when(() => mockGetActiveLicense.call(10)).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Query failed')),
          );
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
        },
        skip: 2,
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          isA<NewInternationalLicenseCubitFailure>().having(
            (s) => s.message,
            'message',
            'Query failed',
          ),
        ],
        verify: (_) {
          verify(() => mockFetchLicenseInfo.call(1)).called(1);
          verify(() => mockGetActiveLicense.call(10)).called(1);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Loaded(canIssue: false)] when driver already has an active international license',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(
            () => mockFetchLicenseInfo.call(1),
          ).thenAnswer((_) async => Right(createLicense(driverId: 10)));
          when(
            () => mockGetActiveLicense.call(10),
          ).thenAnswer((_) async => const Right(5));
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
        },
        skip: 2,
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          NewInternationalLicenseCubitLoaded(
            newInterLicePrevState: NewInternationalLicenseCubitEmpty(
              newInternationalLicenseReadEntity: dummyReadEntity,
            ),
            internationalLicenseID: 5,
            licenseId: 1,
            message:
                'The driver already has an active international license with ID 5.',
            canIssue: false,
          ),
        ],
        verify: (_) {
          verify(() => mockFetchLicenseInfo.call(1)).called(1);
          verify(() => mockGetActiveLicense.call(10)).called(1);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Loading, Loaded(canIssue: true)] when license is Class 3 and driver has no active international license',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(
            () => mockFetchLicenseInfo.call(1),
          ).thenAnswer((_) async => Right(createLicense(driverId: 10)));
          when(
            () => mockGetActiveLicense.call(10),
          ).thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
        },
        skip: 2,
        expect: () => [
          NewInternationalLicenseCubitLoading(),
          NewInternationalLicenseCubitLoaded(
            newInterLicePrevState: NewInternationalLicenseCubitEmpty(
              newInternationalLicenseReadEntity: dummyReadEntity,
            ),
            licenseId: 1,
            message: null,
            canIssue: true,
          ),
        ],
        verify: (_) {
          verify(() => mockFetchLicenseInfo.call(1)).called(1);
          verify(() => mockGetActiveLicense.call(10)).called(1);
        },
      );
    });

    group('issueLicense', () {
      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'does nothing when not in Loaded state',
        build: buildCubit,
        act: (cubit) => cubit.issueLicense(),
        expect: () => <NewInternationalLicenseCubitState>[],
        verify: (_) {
          verifyZeroInteractions(mockIssueLicense);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'does nothing when Loaded state has canIssue=false',
        build: buildCubit,
        seed: () => NewInternationalLicenseCubitLoaded(
          newInterLicePrevState: NewInternationalLicenseCubitEmpty(
            newInternationalLicenseReadEntity: dummyReadEntity,
          ),
          licenseId: 1,
          canIssue: false,
        ),
        act: (cubit) => cubit.issueLicense(),
        expect: () => <NewInternationalLicenseCubitState>[],
        verify: (_) {
          verifyZeroInteractions(mockIssueLicense);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Processing, Success] when issueLicense succeeds',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(
            () => mockFetchLicenseInfo.call(1),
          ).thenAnswer((_) async => Right(createLicense(driverId: 10)));
          when(
            () => mockGetActiveLicense.call(10),
          ).thenAnswer((_) async => const Right(null));
          when(
            () => mockIssueLicense.call((
              licenseID: 1,
              createdUserID: dummyReadEntity.currentUserId,
            )),
          ).thenAnswer(
            (_) async =>
                const Right((interLocalLicenseID: 1, iLApplicationID: 10)),
          );
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
          await cubit.issueLicense();
        },
        skip: 4,
        expect: () => [
          NewInternationalLicenseCubitProcessing(),
          NewInternationalLicenseCubitSuccess(
            newInterLicePrevState: NewInternationalLicenseCubitLoaded(
              newInterLicePrevState: NewInternationalLicenseCubitEmpty(
                newInternationalLicenseReadEntity: dummyReadEntity,
              ),
              canIssue: false,
              licenseId: 1,
            ),
            issueILResult: (interLocalLicenseID: 1, iLApplicationID: 10),
          ),
        ],
        verify: (_) {
          verify(
            () => mockIssueLicense.call((
              licenseID: 1,
              createdUserID: dummyReadEntity.currentUserId,
            )),
          ).called(1);
          verifyNoMoreInteractions(mockIssueLicense);
        },
      );

      blocTest<NewInternationalLicenseCubit, NewInternationalLicenseCubitState>(
        'emits [Processing, Failure] when issueLicense fails',
        build: () {
          when(
            () => mockGetInitDetails.call(),
          ).thenAnswer((_) async => Right(dummyReadEntity));
          when(
            () => mockFetchLicenseInfo.call(1),
          ).thenAnswer((_) async => Right(createLicense(driverId: 10)));
          when(
            () => mockGetActiveLicense.call(10),
          ).thenAnswer((_) async => const Right(null));
          when(
            () => mockIssueLicense.call((
              licenseID: 1,
              createdUserID: dummyReadEntity.currentUserId,
            )),
          ).thenAnswer(
            (_) async => const Left(LocalDatabaseFailure('Database error')),
          );
          return buildCubit();
        },
        act: (cubit) async {
          await cubit.getInitDetails();
          await cubit.onSelectedLicenseID(licenseId: 1);
          await cubit.issueLicense();
        },
        skip: 4,
        expect: () => [
          NewInternationalLicenseCubitProcessing(),
          isA<NewInternationalLicenseCubitFailure>().having(
            (s) => s.message,
            'message',
            'Database error',
          ),
        ],
        verify: (_) {
          verify(
            () => mockIssueLicense.call((
              licenseID: 1,
              createdUserID: dummyReadEntity.currentUserId,
            )),
          ).called(1);
          verifyNoMoreInteractions(mockIssueLicense);
        },
      );
    });
  });
}
