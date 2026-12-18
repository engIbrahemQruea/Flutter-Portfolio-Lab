import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_active_application_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late GetActiveApplicationIDUseCase useCase;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = GetActiveApplicationIDUseCase(mockRepo);
  });

  group('GetActiveApplicationIDUseCase', () {
    test('success', () async {
      when(() => mockRepo.getActiveApplicationsID(applicationTypeId: 1, personId: 2))
          .thenAnswer((_) async => const Right<Failure, int>(5));
      final result = await useCase((applicationTypeId: 1, personId: 2));
      expect(result, const Right<Failure, int>(5));
      verify(() => mockRepo.getActiveApplicationsID(applicationTypeId: 1, personId: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getActiveApplicationsID(applicationTypeId: 1, personId: 2))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase((applicationTypeId: 1, personId: 2));
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.getActiveApplicationsID(applicationTypeId: 1, personId: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
