import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_info_by_license_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}

void main() {
  late MockLicenseRepository mockRepo;
  late FetchLicenseInfoByLicenseIdUseCase useCase;
  late LicenseEntity licenseEntity;

  setUp(() {
    mockRepo = MockLicenseRepository();
    useCase = FetchLicenseInfoByLicenseIdUseCase(mockRepo);
    licenseEntity = LicenseEntity(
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
    );
  });

  group('FetchLicenseInfoByLicenseIdUseCase', () {
    test('success', () async {
      when(() => mockRepo.fetchLicenseInfoById(licenseId: 1))
          .thenAnswer((_) async => Right<Failure, LicenseEntity>(licenseEntity));
      final result = await useCase(1);
      expect(result, Right<Failure, LicenseEntity>(licenseEntity));
      verify(() => mockRepo.fetchLicenseInfoById(licenseId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.fetchLicenseInfoById(licenseId: 1))
          .thenAnswer((_) async => const Left<Failure, LicenseEntity>(LocalDatabaseFailure()));
      final result = await useCase(1);
      expect(result, const Left<Failure, LicenseEntity>(LocalDatabaseFailure()));
      verify(() => mockRepo.fetchLicenseInfoById(licenseId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}