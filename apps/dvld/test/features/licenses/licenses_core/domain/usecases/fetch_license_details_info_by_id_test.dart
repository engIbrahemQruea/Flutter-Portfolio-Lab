import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}
class MockIsLicenseDetainedUseCase extends Mock implements IsLicenseDetainedUseCase {}

void main() {
  late MockLicenseRepository mockRepo;
  late MockIsLicenseDetainedUseCase mockIsLicenseDetainedUseCase;
  late FetchLicenseDetailsInfoByIdUseCase useCase;
  late LicenseDetailsEntity licenseDetailsEntity;

  setUp(() {
    mockRepo = MockLicenseRepository();
    mockIsLicenseDetainedUseCase = MockIsLicenseDetainedUseCase();
    useCase = FetchLicenseDetailsInfoByIdUseCase(mockRepo, mockIsLicenseDetainedUseCase);

    licenseDetailsEntity = LicenseDetailsEntity(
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
    );
  });

  group('FetchLicenseDetailsInfoByIdUseCase', () {
    test('success - not detained', () async {
      when(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1))
          .thenAnswer((_) async => Right<Failure, LicenseDetailsEntity>(licenseDetailsEntity));
      when(() => mockIsLicenseDetainedUseCase.call(1))
          .thenAnswer((_) async => const Right<Failure, bool>(false));

      final result = await useCase(1);

      expect(result.isRight(), isTrue);
      final entity = result.fold((_) => null, (e) => e)!;
      expect(entity.isDetained, isFalse);
      verify(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1)).called(1);
      verify(() => mockIsLicenseDetainedUseCase.call(1)).called(1);
      verifyNoMoreInteractions(mockRepo);
      verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
    });

    test('success - detained', () async {
      when(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1))
          .thenAnswer((_) async => Right<Failure, LicenseDetailsEntity>(licenseDetailsEntity));
      when(() => mockIsLicenseDetainedUseCase.call(1))
          .thenAnswer((_) async => const Right<Failure, bool>(true));

      final result = await useCase(1);

      expect(result.isRight(), isTrue);
      final entity = result.fold((_) => null, (e) => e)!;
      expect(entity.isDetained, isTrue);
      verify(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1)).called(1);
      verify(() => mockIsLicenseDetainedUseCase.call(1)).called(1);
      verifyNoMoreInteractions(mockRepo);
      verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
    });

    test('failure - repository fails', () async {
      when(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1))
          .thenAnswer((_) async => const Left<Failure, LicenseDetailsEntity>(LocalDatabaseFailure()));

      final result = await useCase(1);

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      verify(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1)).called(1);
      verifyNoMoreInteractions(mockIsLicenseDetainedUseCase);
    });

    test('failure - isLicenseDetainedUseCase fails', () async {
      when(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1))
          .thenAnswer((_) async => Right<Failure, LicenseDetailsEntity>(LicenseDetailsEntity(
        licenseID: 1,
        className: 'Class A',
        nationalNo: '123456789',
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        issueReason: 1,
        driverID: 5,
        fullName: 'John Doe',
        gender: 1,
        dateOfBirth: DateTime(2000, 1, 1),
      )));
      when(() => mockIsLicenseDetainedUseCase.call(1))
          .thenAnswer((_) async => const Left<Failure, bool>(LocalDatabaseFailure()));

      final result = await useCase(1);

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      verify(() => mockRepo.fetchLicenseDetailsInfoById(licenseId: 1)).called(1);
      verify(() => mockIsLicenseDetainedUseCase.call(1)).called(1);
    });
  });
}