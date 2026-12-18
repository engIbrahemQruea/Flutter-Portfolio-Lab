import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_init_details_new_international_license_use_case.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

class MockGetApplicationTypesInfoByIDUseCase extends Mock
    implements GetApplicationTypesInfoByIDUseCase {}

void main() {
  late MockGetDataSharedPrefUseCase mockGetDataSharedPrefUseCase;
  late MockGetApplicationTypesInfoByIDUseCase
  mockApplicationTypesInfoByIDUseCase;
  late GetInitDetailsNewInternationalLicenseUseCase useCase;

  setUp(() {
    mockGetDataSharedPrefUseCase = MockGetDataSharedPrefUseCase();
    mockApplicationTypesInfoByIDUseCase =
        MockGetApplicationTypesInfoByIDUseCase();
    useCase = GetInitDetailsNewInternationalLicenseUseCase(
      mockGetDataSharedPrefUseCase,
      mockApplicationTypesInfoByIDUseCase,
    );
  });

  group('GetInitDetailsNewInternationalLicenseUseCase', () {
    test('success - returns NewInternationalLicenseReadEntity', () async {
      final loginInfo = LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'test_user',
        password: 'pass',
        isActive: true,
      );

      final applicationType = ApplicationTypeEntity(
        applicationTypeId:
            EnumApplicationTypes.newInternationalDrivingLicense.value,
        applicationTypeTitle: 'New International Driving License',
        applicationTypeFees: 100.0,
      );

      when(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).thenAnswer((_) async => loginInfo);
      when(
        () => mockApplicationTypesInfoByIDUseCase.call(
          EnumApplicationTypes.newInternationalDrivingLicense.value,
        ),
      ).thenAnswer(
        (_) async => Right<Failure, ApplicationTypeEntity>(applicationType),
      );

      final result = await useCase();

      expect(result.isRight(), isTrue);
      final entity = result.fold((_) => null, (e) => e)!;
      expect(entity.loginEntity, equals(loginInfo));
      expect(entity.applicationTypeEntity, equals(applicationType));
      verify(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).called(1);
      verify(
        () => mockApplicationTypesInfoByIDUseCase.call(
          EnumApplicationTypes.newInternationalDrivingLicense.value,
        ),
      ).called(1);
      verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
      verifyNoMoreInteractions(mockApplicationTypesInfoByIDUseCase);
    });

    test('failure - login info not found', () async {
      when(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).thenAnswer((_) async => null);

      final result = await useCase();

      expect(result.isLeft(), isTrue);
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<NotFoundFailure>());
      expect(
        (failure as NotFoundFailure).message,
        equals('Not found for data user register'),
      );
      verify(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).called(1);
      verifyNever(() => mockApplicationTypesInfoByIDUseCase.call(any()));
    });

    test('failure - application type info not found', () async {
      final loginInfo = LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'test_user',
        password: 'pass',
        isActive: true,
      );

      when(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).thenAnswer((_) async => loginInfo);
      when(
        () => mockApplicationTypesInfoByIDUseCase.call(
          EnumApplicationTypes.newInternationalDrivingLicense.value,
        ),
      ).thenAnswer(
        (_) async => const Left<Failure, ApplicationTypeEntity>(
          LocalDatabaseFailure('Not found'),
        ),
      );

      final result = await useCase();

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      verify(
        () => mockGetDataSharedPrefUseCase.call(
          stringKey: sharedPrefKeyCurrentUser,
        ),
      ).called(1);
      verify(
        () => mockApplicationTypesInfoByIDUseCase.call(
          EnumApplicationTypes.newInternationalDrivingLicense.value,
        ),
      ).called(1);
      verifyNoMoreInteractions(mockGetDataSharedPrefUseCase);
      verifyNoMoreInteractions(mockApplicationTypesInfoByIDUseCase);
    });
  });
}
