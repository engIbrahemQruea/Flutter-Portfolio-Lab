import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart'
    show LocalDatabaseFailure, NotFoundFailure, BusinessRuleFailure;
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_license_class_by_license_class_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/renew_license_entity.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/use_case/init_renew_license_app_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart'
    show LoginEntity;
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetApplicationTypesInfoByIDUseCase extends Mock
    implements GetApplicationTypesInfoByIDUseCase {}

class MockGetLicenseClassByLicenseClassIdUseCase extends Mock
    implements GetLicenseClassByLicenseClassIdUseCase {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

void main() {
  group('InitRenewLicenseAppUseCase', () {
    late MockGetApplicationTypesInfoByIDUseCase
    mockGetApplicationTypesInfoByIDUseCase;
    late MockGetLicenseClassByLicenseClassIdUseCase
    mockGetLicenseClassByLicenseClassIdUseCase;
    late MockLicenseRepository mockLicenseRepository;
    late MockGetDataSharedPrefUseCase mockGetDataSharedPrefUseCase;
    late InitRenewLicenseAppUseCase useCase;

    const int tLicenseId = 1;

    late LicenseEntity tLicenseEntity;
    late LicenseClassEntity tLicenseClassEntity;
    late ApplicationTypeEntity tApplicationTypeEntity;
    late LoginEntity tLoginEntity;
    late RenewLicenseEntity tExpectedEntity;

    setUpAll(() {
      registerFallbackValue(
        LicenseEntity(
          licenseID: 0,
          applicationId: 0,
          driverId: 0,
          licenseClass: 0,
          issueDate: DateTime(2020, 1, 1),
          expirationDate: DateTime(2025, 1, 1),
          notes: null,
          paidFees: 0.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 0,
        ),
      );
      registerFallbackValue(
        const LicenseClassEntity(
          licenseClassId: 0,
          className: '',
          classDescription: '',
          minimumAllowedAge: 0,
          defaultValidityLength: 0,
          classFees: 0.0,
        ),
      );
      registerFallbackValue(
        const ApplicationTypeEntity(
          applicationTypeId: 2,
          applicationTypeTitle: '',
          applicationTypeFees: 0.0,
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
    });

    setUp(() {
      mockGetApplicationTypesInfoByIDUseCase =
          MockGetApplicationTypesInfoByIDUseCase();
      mockGetLicenseClassByLicenseClassIdUseCase =
          MockGetLicenseClassByLicenseClassIdUseCase();
      mockLicenseRepository = MockLicenseRepository();
      mockGetDataSharedPrefUseCase = MockGetDataSharedPrefUseCase();

      useCase = InitRenewLicenseAppUseCase(
        mockGetApplicationTypesInfoByIDUseCase,
        mockGetLicenseClassByLicenseClassIdUseCase,
        mockLicenseRepository,
        mockGetDataSharedPrefUseCase,
      );

      tLicenseEntity = LicenseEntity(
        licenseID: 1,
        applicationId: 10,
        driverId: 100,
        licenseClass: 3,
        issueDate: DateTime(2020, 1, 15),
        expirationDate: DateTime(2025, 1, 15),
        notes: 'Test license',
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 5,
      );

      tLicenseClassEntity = const LicenseClassEntity(
        licenseClassId: 3,
        className: 'Class 3 - Motorcycle',
        classDescription: 'Motorcycle license',
        minimumAllowedAge: 18,
        defaultValidityLength: 5,
        classFees: 30.0,
      );

      tApplicationTypeEntity = ApplicationTypeEntity(
        applicationTypeId: EnumApplicationTypes.renewLocalDrivingLicense.value,
        applicationTypeTitle: 'Renew Local Driving License',
        applicationTypeFees: 50.0,
      );

      tLoginEntity = const LoginEntity(
        userId: 42,
        personId: 50,
        userName: 'test_user',
        password: 'password123',
        isActive: true,
      );

      tExpectedEntity = RenewLicenseEntity(
        tLicenseEntity,
        tLicenseClassEntity,
        tApplicationTypeEntity.applicationTypeFees,
        tLoginEntity,
      );
    });

    void arrangeCommonStubs() {
      when(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).thenAnswer((_) async => tLoginEntity);

      when(
        () => mockGetLicenseClassByLicenseClassIdUseCase.call(
          tLicenseEntity.licenseClass,
        ),
      ).thenAnswer((_) async => Right(tLicenseClassEntity));

      when(
        () => mockGetApplicationTypesInfoByIDUseCase.call(
          EnumApplicationTypes.renewLocalDrivingLicense.value,
        ),
      ).thenAnswer((_) async => Right(tApplicationTypeEntity));
    }

    group('successful initialization', () {
      test(
        'returns Right(RenewLicenseEntity) when all dependencies succeed',
        () async {
          // Arrange
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          arrangeCommonStubs();

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(Right(tExpectedEntity)));

          verify(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).called(1);

          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);

          verify(
            () => mockGetLicenseClassByLicenseClassIdUseCase.call(
              tLicenseEntity.licenseClass,
            ),
          ).called(1);

          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.renewLocalDrivingLicense.value,
            ),
          ).called(1);

          verifyNoMoreInteractions(mockLicenseRepository);
          verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
          verifyNoMoreInteractions(mockGetLicenseClassByLicenseClassIdUseCase);
          verifyNoMoreInteractions(mockGetApplicationTypesInfoByIDUseCase);
        },
      );
    });

    group('failure propagation', () {
      test('returns Left(Failure) when fetchLicenseInfoById fails', () async {
        // Arrange
        const tFailure = NotFoundFailure('License not found');
        when(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Must stub getDataSharedPrefUseCase as it's called before fold
        when(
          () => mockGetDataSharedPrefUseCase.call(
            stringKey: sharedPrefKeyCurrentUser,
          ),
        ).thenAnswer((_) async => tLoginEntity);

        // Act
        final result = await useCase.call(licenseId: tLicenseId);

        // Assert
        expect(result, equals(const Left(tFailure)));
        verify(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).called(1);
        verify(
          () => mockGetDataSharedPrefUseCase.call(
            stringKey: sharedPrefKeyCurrentUser,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockLicenseRepository);
        verifyNever(
          () => mockGetLicenseClassByLicenseClassIdUseCase.call(any()),
        );
        verifyNever(() => mockGetApplicationTypesInfoByIDUseCase.call(any()));
      });

      test(
        'throws when getDataSharedPrefUseCase returns null (use case assumes logged in user)',
        () async {
          // Arrange
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          when(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).thenAnswer((_) async => null);

          // Act
          Future<void> callUseCase() => useCase.call(licenseId: tLicenseId);

          // Assert
          await expectLater(callUseCase(), throwsA(isA<TypeError>()));

          verify(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
        },
      );

      test(
        'returns Left(Failure) when getLicenseClassByLicenseClassIdUseCase fails',
        () async {
          // Arrange
          const tFailure = NotFoundFailure('License class not found');
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          arrangeCommonStubs();
          when(
            () => mockGetLicenseClassByLicenseClassIdUseCase.call(
              tLicenseEntity.licenseClass,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
          verify(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verify(
            () => mockGetLicenseClassByLicenseClassIdUseCase.call(
              tLicenseEntity.licenseClass,
            ),
          ).called(1);
          verifyNever(() => mockGetApplicationTypesInfoByIDUseCase.call(any()));
        },
      );

      test(
        'returns Left(Failure) when getApplicationTypesInfoByIDUseCase fails',
        () async {
          // Arrange
          const tFailure = NotFoundFailure('Application type not found');
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          arrangeCommonStubs();
          when(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.renewLocalDrivingLicense.value,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
          verify(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).called(1);
          verify(
            () => mockGetDataSharedPrefUseCase.call(
              stringKey: sharedPrefKeyCurrentUser,
            ),
          ).called(1);
          verify(
            () => mockGetLicenseClassByLicenseClassIdUseCase.call(
              tLicenseEntity.licenseClass,
            ),
          ).called(1);
          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.renewLocalDrivingLicense.value,
            ),
          ).called(1);
        },
      );

      test('propagates LocalDatabaseFailure from license repository', () async {
        // Arrange
        const tFailure = LocalDatabaseFailure('Database error');
        when(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Left(tFailure));

        // Must stub getDataSharedPrefUseCase as it's called before fold
        when(
          () => mockGetDataSharedPrefUseCase.call(
            stringKey: sharedPrefKeyCurrentUser,
          ),
        ).thenAnswer((_) async => tLoginEntity);

        // Act
        final result = await useCase.call(licenseId: tLicenseId);

        // Assert
        expect(result, equals(const Left(tFailure)));
      });

      test(
        'propagates BusinessRuleFailure from license class use case',
        () async {
          // Arrange
          const tFailure = BusinessRuleFailure('Invalid license class');
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          arrangeCommonStubs();
          when(
            () => mockGetLicenseClassByLicenseClassIdUseCase.call(
              tLicenseEntity.licenseClass,
            ),
          ).thenAnswer((_) async => const Left(tFailure));

          // Act
          final result = await useCase.call(licenseId: tLicenseId);

          // Assert
          expect(result, equals(const Left(tFailure)));
        },
      );
    });

    group('parameter passing', () {
      test('passes correct licenseId to fetchLicenseInfoById', () async {
        // Arrange
        when(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => Right(tLicenseEntity));

        arrangeCommonStubs();

        // Act
        await useCase.call(licenseId: tLicenseId);

        // Assert
        verify(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).called(1);
      });

      test('passes correct stringKey to getDataSharedPrefUseCase', () async {
        // Arrange
        when(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => Right(tLicenseEntity));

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
        'passes licenseClass from licenseEntity to getLicenseClassByLicenseClassIdUseCase',
        () async {
          // Arrange
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          arrangeCommonStubs();

          // Act
          await useCase.call(licenseId: tLicenseId);

          // Assert
          verify(
            () => mockGetLicenseClassByLicenseClassIdUseCase.call(
              tLicenseEntity.licenseClass,
            ),
          ).called(1);
        },
      );

      test(
        'passes renewLocalDrivingLicense enum value to getApplicationTypesInfoByIDUseCase',
        () async {
          // Arrange
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));

          arrangeCommonStubs();

          // Act
          await useCase.call(licenseId: tLicenseId);

          // Assert
          verify(
            () => mockGetApplicationTypesInfoByIDUseCase.call(
              EnumApplicationTypes.renewLocalDrivingLicense.value,
            ),
          ).called(1);
        },
      );
    });

    group('with different license classes', () {
      test('works with license class 1 (Motorcycle)', () async {
        // Arrange
        final licenseClass1 = tLicenseEntity.copyWith(licenseClass: 1);
        final classEntity1 = const LicenseClassEntity(
          licenseClassId: 1,
          className: 'Class 1 - Motorcycle',
          classDescription: 'Motorcycle',
          minimumAllowedAge: 18,
          defaultValidityLength: 10,
          classFees: 25.0,
        );

        when(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => Right(licenseClass1));

        when(
          () => mockGetDataSharedPrefUseCase.call(
            stringKey: sharedPrefKeyCurrentUser,
          ),
        ).thenAnswer((_) async => tLoginEntity);

        when(
          () => mockGetLicenseClassByLicenseClassIdUseCase.call(1),
        ).thenAnswer((_) async => Right(classEntity1));

        when(
          () => mockGetApplicationTypesInfoByIDUseCase.call(
            EnumApplicationTypes.renewLocalDrivingLicense.value,
          ),
        ).thenAnswer((_) async => Right(tApplicationTypeEntity));

        // Act
        final result = await useCase.call(licenseId: tLicenseId);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (failure) => fail('Expected Right but got Left: $failure'),
          (entity) {
            expect(entity.licenseEntity.licenseClass, equals(1));
            expect(entity.licenseClassEntity.licenseClassId, equals(1));
          },
        );
      });

      test('works with license class 2 (Car)', () async {
        // Arrange
        final licenseClass2 = tLicenseEntity.copyWith(licenseClass: 2);
        final classEntity2 = const LicenseClassEntity(
          licenseClassId: 2,
          className: 'Class 2 - Car',
          classDescription: 'Car',
          minimumAllowedAge: 21,
          defaultValidityLength: 10,
          classFees: 40.0,
        );

        when(
          () =>
              mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => Right(licenseClass2));

        when(
          () => mockGetDataSharedPrefUseCase.call(
            stringKey: sharedPrefKeyCurrentUser,
          ),
        ).thenAnswer((_) async => tLoginEntity);

        when(
          () => mockGetLicenseClassByLicenseClassIdUseCase.call(2),
        ).thenAnswer((_) async => Right(classEntity2));

        when(
          () => mockGetApplicationTypesInfoByIDUseCase.call(
            EnumApplicationTypes.renewLocalDrivingLicense.value,
          ),
        ).thenAnswer((_) async => Right(tApplicationTypeEntity));

        // Act
        final result = await useCase.call(licenseId: tLicenseId);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (failure) => fail('Expected Right but got Left: $failure'),
          (entity) {
            expect(entity.licenseEntity.licenseClass, equals(2));
            expect(entity.licenseClassEntity.licenseClassId, equals(2));
          },
        );
      });
    });
  });
}
