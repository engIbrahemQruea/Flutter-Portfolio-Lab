import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_id_by_local_app_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}

void main() {
  late MockLicenseRepository mockRepo;
  late FetchLicenseIdByLocalAppIdUseCase useCase;

  setUp(() {
    mockRepo = MockLicenseRepository();
    useCase = FetchLicenseIdByLocalAppIdUseCase(mockRepo);
  });

  group('FetchLicenseIdByLocalAppIdUseCase', () {
    test('success', () async {
      when(() => mockRepo.fetchLicenseIdByLocalAppId(localDLAppId: 1))
          .thenAnswer((_) async => const Right<Failure, int?>(5));
      final result = await useCase(1);
      expect(result, const Right<Failure, int?>(5));
      verify(() => mockRepo.fetchLicenseIdByLocalAppId(localDLAppId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('success - null result', () async {
      when(() => mockRepo.fetchLicenseIdByLocalAppId(localDLAppId: 1))
          .thenAnswer((_) async => const Right<Failure, int?>(null));
      final result = await useCase(1);
      expect(result, const Right<Failure, int?>(null));
      verify(() => mockRepo.fetchLicenseIdByLocalAppId(localDLAppId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.fetchLicenseIdByLocalAppId(localDLAppId: 1))
          .thenAnswer((_) async => const Left<Failure, int?>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, int?>(failure));
      verify(() => mockRepo.fetchLicenseIdByLocalAppId(localDLAppId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}