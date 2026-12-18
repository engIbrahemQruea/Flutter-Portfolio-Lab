import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show
        Failure,
        LocalDatabaseFailure,
        NotFoundFailure,
        BusinessRuleFailure,
        IssueReason;
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/release_detained_license/domain/entities/release_detained_license_read_entity.dart';
import 'package:dvld/features/applications/release_detained_license/domain/use_case/get_release_details_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart'
    show LoginEntity;
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

class MockGetUserInfoByUserIdUseCase extends Mock
    implements GetUserInfoByUserIdUseCase {}

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

class MockGetApplicationTypesInfoByIDUseCase extends Mock
    implements GetApplicationTypesInfoByIDUseCase {}

void main() {
  group('GetReleaseDetailsUseCase', () {
    late MockDetainLicensesRepository mockDetainLicensesRepository;
    late MockGetUserInfoByUserIdUseCase mockGetUserInfoByUserIdUseCase;
    late MockGetDataSharedPrefUseCase mockGetDataSharedPrefUseCase;
    late MockGetApplicationTypesInfoByIDUseCase
    mockGetApplicationTypesInfoByIDUseCase;
    late GetReleaseDetailsUseCase useCase;

    const int tLicenseId = 1;

    late DetainLicensesEntity tDetainLicense;
    late LoginEntity tLoginEntity;
    late ApplicationTypeEntity tApplicationTypeEntity;
    late UserEntity tUserEntity;
    late ReleaseDetainedLicenseReadEntity tExpectedEntity;

    setUpAll(() {
      registerFallbackValue(
        DetainLicensesEntity(
          detainLicenseID: 0,
          licenseID: 0,
          fineFees: 0.0,
          detainDate: DateTime(2020, 1, 1),
          isReleased: 0,
          createdByUserID: 0,
          releaseDate: null,
          releasedByUserID: null,
          releasedByApplicationID: null,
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
      registerFallbackValue(
        const ApplicationTypeEntity(
          applicationTypeId: 5,
          applicationTypeTitle: '',
          applicationTypeFees: 0.0,
        ),
      );
      registerFallbackValue(
        const UserEntity(
          userID: 0,
          personID: 0,
          userName: '',
          password: '',
          isActive: true,
        ),
      );
    });

    setUp(() {
      mockDetainLicensesRepository = MockDetainLicensesRepository();
      mockGetUserInfoByUserIdUseCase = MockGetUserInfoByUserIdUseCase();
      mockGetDataSharedPrefUseCase = MockGetDataSharedPrefUseCase();
      mockGetApplicationTypesInfoByIDUseCase =
          MockGetApplicationTypesInfoByIDUseCase();

      useCase = GetReleaseDetailsUseCase(
        mockDetainLicensesRepository,
        mockGetUserInfoByUserIdUseCase,
        mockGetDataSharedPrefUseCase,
        mockGetApplicationTypesInfoByIDUseCase,
      );

      tDetainLicense = DetainLicensesEntity(
        detainLicenseID: 10,
        licenseID: 100,
        fineFees: 50.0,
        detainDate: DateTime(2024, 1, 15),
        isReleased: 0,
        createdByUserID: 5,
        releaseDate: null,
        releasedByUserID: null,
        releasedByApplicationID: null,
      );

      tLoginEntity = const LoginEntity(
        userId: 42,
        personId: 50,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );

      tApplicationTypeEntity = ApplicationTypeEntity(
        applicationTypeId:
            EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
        applicationTypeTitle: 'Release Detained Local Driving License',
        applicationTypeFees: 30.0,
      );

      tUserEntity = const UserEntity(
        userID: 5,
        personID: 50,
        userName: 'detain_user',
        password: 'detain_pass',
        isActive: true,
      );

      tExpectedEntity = ReleaseDetainedLicenseReadEntity(
        detainLicensesEntity: tDetainLicense,
        applicationTypeEntity: tApplicationTypeEntity,
        loginEntity: tLoginEntity,
        userEntity: tUserEntity,
      );
    });

    void arrangeCommonStubs() {
      when(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).thenAnswer((_) async => tLoginEntity);

      when(
        () => mockGetApplicationTypesInfoByIDUseCase.call(
          EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
        ),
      ).thenAnswer((_) async => Right(tApplicationTypeEntity));

      when(
        () =>
            mockGetUserInfoByUserIdUseCase.call(tDetainLicense.createdByUserID),
      ).thenAnswer((_) async => Right(tUserEntity));
    }

    group('successful get release details', () {
      test(
        'returns Right(ReleaseDetainedLicenseReadEntity) when all dependencies succeed',
        () async {
          // Arrange
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          arrangeCommonStubs();

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(Right(tExpectedEntity)));

          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);

          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);

          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).called(1);

          verify(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).called(1);

          verifyNoMoreInteractions(mockDetainLicensesRepository);
          verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
          verifyNoMoreInteractions(mockGetApplicationTypesInfoByIDUseCase);
          verifyNoMoreInteractions(mockGetUserInfoByUserIdUseCase);
        },
      );
    });

    group('failure propagation', () {
      test(
        'returns Left(Failure) when getDetainLicenseInfoByLicenseId fails',
        () async {
          // Arrange
          const tFailure = NotFoundFailure('Detained license not found');
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verifyNever(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          );
          verifyNever(() => mockGetApplicationTypesInfoByIDUseCase.call(any()));
          verifyNever(() => mockGetUserInfoByUserIdUseCase.call(any()));
        },
      );

      test(
        'returns Left(Failure) when getDataSharedPrefUseCase returns null',
        () async {
          // Arrange
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => null);

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold(
            (failure) => expect(failure, isA<Failure>()),
            (_) => fail('Expected Left but got Right'),
          );

          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verifyNever(() => mockGetApplicationTypesInfoByIDUseCase.call(any()));
          verifyNever(() => mockGetUserInfoByUserIdUseCase.call(any()));
        },
      );

      test(
        'returns Left(Failure) when getApplicationTypesInfoByIDUseCase fails',
        () async {
          // Arrange
          const tFailure = NotFoundFailure('Application type not found');
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);

          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Must stub getUserInfoByUserIdUseCase as it's called after
          when(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).thenAnswer((_) async => Right(tUserEntity));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).called(1);
          verifyNever(() => mockGetUserInfoByUserIdUseCase.call(any()));
        },
      );

      test(
        'returns Left(Failure) when getUserInfoByUserIdUseCase fails',
        () async {
          // Arrange
          const tFailure = NotFoundFailure('User not found');
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          arrangeCommonStubs();
          when(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).called(1);
          verify(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).called(1);
        },
      );

      test(
        'returns Left(Failure) when getUserInfoByUserIdUseCase returns null',
        () async {
          // Arrange
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          arrangeCommonStubs();
          when(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).thenAnswer((_) async => const Right(null));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold(
            (failure) => expect(failure, isA<NotFoundFailure>()),
            (_) => fail('Expected Left but got Right'),
          );

          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).called(1);
          verify(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).called(1);
        },
      );

      test(
        'propagates LocalDatabaseFailure from detain licenses repository',
        () async {
          // Arrange
          const tFailure = LocalDatabaseFailure('Database error');
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Must stub getDataSharedPrefUseCase as it's called after
          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
        },
      );

      test(
        'propagates BusinessRuleFailure from application types use case',
        () async {
          // Arrange
          const tFailure = BusinessRuleFailure('Invalid application type');
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => tLoginEntity);

          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Must stub getUserInfoByUserIdUseCase as it's called after
          when(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).thenAnswer((_) async => Right(tUserEntity));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
        },
      );
    });

    group('parameter passing', () {
      test(
        'passes correct licenseId to getDetainLicenseInfoByLicenseId',
        () async {
          // Arrange
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          arrangeCommonStubs();

          // Act
          await useCase.call(licenseId: tLicenseId);

          // Assert
          verify(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).called(1);
        },
      );

      test('passes correct stringKey to getDataSharedPrefUseCase', () async {
        // Arrange
        when(
          () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tDetainLicense));

        arrangeCommonStubs();

        // Act
        await useCase.call(licenseId: tLicenseId);

        // Assert
        verify(
          () => mockGetDataSharedPrefUseCase.call(
            stringKey: sharedPrefKeyCurrentUser,
          ),
        ).called(1);
      });

      test(
        'passes correct application type enum to getApplicationTypesInfoByIDUseCase',
        () async {
          // Arrange
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          arrangeCommonStubs();

          // Act
          await useCase.call(licenseId: tLicenseId);

          // Assert
          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.releaseDetainedLocalDrivingLicense.value,
            ),
          ).called(1);
        },
      );

      test(
        'passes createdByUserID from detainLicense to getUserInfoByUserIdUseCase',
        () async {
          // Arrange
          when(
            () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tDetainLicense));

          arrangeCommonStubs();

          // Act
          await useCase.call(licenseId: tLicenseId);

          // Assert
          verify(
            () => mockGetUserInfoByUserIdUseCase.call(
              tDetainLicense.createdByUserID,
            ),
          ).called(1);
        },
      );
    });

    group('with different detain license data', () {
      test('works with released detain license', () async {
        // Arrange
        final releasedDetainLicense = DetainLicensesEntity(
          detainLicenseID: tDetainLicense.detainLicenseID,
          licenseID: tDetainLicense.licenseID,
          fineFees: tDetainLicense.fineFees,
          detainDate: tDetainLicense.detainDate,
          isReleased: 1,
          createdByUserID: tDetainLicense.createdByUserID,
          releaseDate: DateTime(2024, 2, 1),
          releasedByUserID: 20,
          releasedByApplicationID: 200,
        );

        when(
          () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(releasedDetainLicense));

        arrangeCommonStubs();

        // Act
        final result = await useCase.call(licenseId: tLicenseId);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (failure) => fail('Expected Right but got Left: $failure'),
          (entity) {
            expect(entity.detainLicensesEntity.isReleased, equals(1));
            expect(entity.detainLicensesEntity.releaseDate, isNotNull);
            expect(entity.detainLicensesEntity.releasedByUserID, equals(20));
          },
        );
      });

      test('works with different fine fees', () async {
        // Arrange
        final detainWithDifferentFees = DetainLicensesEntity(
          detainLicenseID: tDetainLicense.detainLicenseID,
          licenseID: tDetainLicense.licenseID,
          fineFees: 100.0,
          detainDate: tDetainLicense.detainDate,
          isReleased: tDetainLicense.isReleased,
          createdByUserID: tDetainLicense.createdByUserID,
          releaseDate: tDetainLicense.releaseDate,
          releasedByUserID: tDetainLicense.releasedByUserID,
          releasedByApplicationID: tDetainLicense.releasedByApplicationID,
        );

        when(
          () => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(detainWithDifferentFees));

        arrangeCommonStubs();

        // Act
        final result = await useCase.call(licenseId: tLicenseId);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (failure) => fail('Expected Right but got Left: $failure'),
          (entity) {
            expect(entity.detainLicensesEntity.fineFees, equals(100.0));
          },
        );
      });
    });
  });
}
