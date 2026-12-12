import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/international_license_details_read_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_international_license_details_by_international_id_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInternationalLicenseRepository extends Mock
    implements InternationalLicenseRepository {}

class MockFetchLicenseDetailsInfoByIdUseCase extends Mock
    implements FetchLicenseDetailsInfoByIdUseCase {}

void main() {
  late MockInternationalLicenseRepository mockInternationalLicenseRepository;
  late MockFetchLicenseDetailsInfoByIdUseCase
  mockFetchLicenseDetailsInfoByIdUseCase;
  late GetInternationalLicenseDetailsByInternationalIdUseCase useCase;

  late InternationalLicenseEntity dummyInternationalLicense;
  late InternationalLicenseDetailsReadEntity dummyLicenseDetails;

  setUp(() {
    mockInternationalLicenseRepository = MockInternationalLicenseRepository();
    mockFetchLicenseDetailsInfoByIdUseCase =
        MockFetchLicenseDetailsInfoByIdUseCase();
    useCase = GetInternationalLicenseDetailsByInternationalIdUseCase(
      mockInternationalLicenseRepository,
      mockFetchLicenseDetailsInfoByIdUseCase,
    );

    dummyInternationalLicense = InternationalLicenseEntity(
      internationalLicenseId: 1,
      applicationId: 10,
      driverId: 5,
      issuedUsingLocalLicenseId: 1,
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      createdByUserID: 1,
    );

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

  group('GetInternationalLicenseDetailsByInternationalIdUseCase', () {
    test('success - returns combined details', () async {
      when(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).thenAnswer(
        (_) async => Right<Failure, InternationalLicenseEntity>(
          InternationalLicenseEntity(
            internationalLicenseId: 1,
            applicationId: 10,
            driverId: 5,
            issuedUsingLocalLicenseId: 1,
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
            isActive: true,
            createdByUserID: 1,
          ),
        ),
      );
      when(() => mockFetchLicenseDetailsInfoByIdUseCase.call(1)).thenAnswer(
        (_) async => Right<Failure, LicenseDetailsEntity>(
          LicenseDetailsEntity(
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
        ),
      );

      final result = await useCase(1);

      expect(result.isRight(), isTrue);
      final entity = result.fold((_) => null, (e) => e)!;
      expect(entity.internationalLicenseEntity, isNotNull);
      expect(entity.licenseDetailsEntity, isNotNull);
      verify(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).called(1);
      verify(() => mockFetchLicenseDetailsInfoByIdUseCase.call(1)).called(1);
      verifyNoMoreInteractions(mockInternationalLicenseRepository);
      verifyNoMoreInteractions(mockFetchLicenseDetailsInfoByIdUseCase);
    });

    test('failure - international license not found', () async {
      when(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).thenAnswer(
        (_) async =>
            const Left<Failure, InternationalLicenseEntity>(NotFoundFailure()),
      );

      final result = await useCase(1);

      expect(result.isLeft(), isTrue);
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<NotFoundFailure>());
      verify(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).called(1);
      verifyNever(() => mockFetchLicenseDetailsInfoByIdUseCase.call(any()));
    });

    test('failure - license details not found', () async {
      when(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).thenAnswer(
        (_) async => Right<Failure, InternationalLicenseEntity>(
          InternationalLicenseEntity(
            internationalLicenseId: 1,
            applicationId: 10,
            driverId: 5,
            issuedUsingLocalLicenseId: 1,
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
            isActive: true,
            createdByUserID: 1,
          ),
        ),
      );
      when(() => mockFetchLicenseDetailsInfoByIdUseCase.call(1)).thenAnswer(
        (_) async => const Left<Failure, LicenseDetailsEntity>(
          LocalDatabaseFailure('Details not found'),
        ),
      );

      final result = await useCase(1);

      expect(result.isLeft(), isTrue);
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<LocalDatabaseFailure>());
      verify(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).called(1);
      verify(() => mockFetchLicenseDetailsInfoByIdUseCase.call(1)).called(1);
      verifyNoMoreInteractions(mockInternationalLicenseRepository);
      verifyNoMoreInteractions(mockFetchLicenseDetailsInfoByIdUseCase);
    });

    test('failure - repository returns failure', () async {
      const dbFailure = LocalDatabaseFailure('Database error');
      when(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).thenAnswer(
        (_) async => const Left<Failure, InternationalLicenseEntity>(dbFailure),
      );

      final result = await useCase(1);

      expect(result.isLeft(), isTrue);
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, equals(dbFailure));
      verify(
        () => mockInternationalLicenseRepository
            .getInternationalLicenseInfoById(internationalLicenseId: 1),
      ).called(1);
      verifyNever(() => mockFetchLicenseDetailsInfoByIdUseCase.call(any()));
    });
  });
}
