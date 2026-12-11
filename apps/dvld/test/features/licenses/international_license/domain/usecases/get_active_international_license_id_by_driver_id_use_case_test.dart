import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_active_international_license_id_by_driver_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInternationalLicenseRepository extends Mock
    implements InternationalLicenseRepository {}

void main() {
  late MockInternationalLicenseRepository mockRepository;
  late GetActiveInternationalLicenseIdByDriverIdUseCase useCase;

  setUp(() {
    mockRepository = MockInternationalLicenseRepository();
    useCase = GetActiveInternationalLicenseIdByDriverIdUseCase(mockRepository);
  });

  group('GetActiveInternationalLicenseIdByDriverIdUseCase', () {
    test('success - returns active license ID', () async {
      when(() => mockRepository.getActiveInternationalLicenseIDByDriverID(driverId: 1))
          .thenAnswer((_) async => const Right<Failure, int?>(5));

      final result = await useCase(1);

      expect(result, const Right<Failure, int?>(5));
      verify(() => mockRepository.getActiveInternationalLicenseIDByDriverID(driverId: 1)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('success - returns null when no active license', () async {
      when(() => mockRepository.getActiveInternationalLicenseIDByDriverID(driverId: 1))
          .thenAnswer((_) async => const Right<Failure, int?>(null));

      final result = await useCase(1);

      expect(result, const Right<Failure, int?>(null));
      verify(() => mockRepository.getActiveInternationalLicenseIDByDriverID(driverId: 1)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('failure - repository returns failure', () async {
      const failure = LocalDatabaseFailure('Database error');
      when(() => mockRepository.getActiveInternationalLicenseIDByDriverID(driverId: 1))
          .thenAnswer((_) async => const Left<Failure, int?>(failure));

      final result = await useCase(1);

      expect(result, const Left<Failure, int?>(failure));
      verify(() => mockRepository.getActiveInternationalLicenseIDByDriverID(driverId: 1)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });
  });
}