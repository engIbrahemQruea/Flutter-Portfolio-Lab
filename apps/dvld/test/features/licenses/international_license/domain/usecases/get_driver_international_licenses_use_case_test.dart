import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_driver_international_licenses_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInternationalLicenseRepository extends Mock
    implements InternationalLicenseRepository {}

void main() {
  late MockInternationalLicenseRepository mockRepository;
  late GetDriverInternationalLicensesUseCase useCase;

  setUp(() {
    mockRepository = MockInternationalLicenseRepository();
    useCase = GetDriverInternationalLicensesUseCase(mockRepository);
  });

  group('GetDriverInternationalLicensesUseCase', () {
    test('success - returns licenses for driver', () async {
      final licenseList = [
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
        InternationalLicenseEntity(
          internationalLicenseId: 2,
          applicationId: 20,
          driverId: 5,
          issuedUsingLocalLicenseId: 2,
          issueDate: DateTime(2024, 2, 1),
          expirationDate: DateTime(2034, 2, 1),
          isActive: true,
          createdByUserID: 1,
        ),
      ];

      when(() => mockRepository.getDriverInternationalLicenses(driverId: 5))
          .thenAnswer((_) async => Right<Failure, List<InternationalLicenseEntity>>(licenseList));

      final result = await useCase(5);

      expect(result.isRight(), isTrue);
      final licenses = result.fold((_) => <InternationalLicenseEntity>[], (e) => e);
      expect(licenses.length, equals(2));
      expect(licenses[0].internationalLicenseId, equals(1));
      expect(licenses[1].internationalLicenseId, equals(2));
      verify(() => mockRepository.getDriverInternationalLicenses(driverId: 5)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('success - returns empty list when no licenses', () async {
      when(() => mockRepository.getDriverInternationalLicenses(driverId: 5))
          .thenAnswer((_) async => const Right<Failure, List<InternationalLicenseEntity>>([]));

      final result = await useCase(5);

      expect(result.isRight(), isTrue);
      final licenses = result.fold((_) => <InternationalLicenseEntity>[], (e) => e);
      expect(licenses, isEmpty);
      verify(() => mockRepository.getDriverInternationalLicenses(driverId: 5)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('failure - repository returns failure', () async {
      const failure = LocalDatabaseFailure('Database error');
      when(() => mockRepository.getDriverInternationalLicenses(driverId: 5))
          .thenAnswer((_) async => const Left<Failure, List<InternationalLicenseEntity>>(failure));

      final result = await useCase(5);

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), equals(failure));
      verify(() => mockRepository.getDriverInternationalLicenses(driverId: 5)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });
  });
}