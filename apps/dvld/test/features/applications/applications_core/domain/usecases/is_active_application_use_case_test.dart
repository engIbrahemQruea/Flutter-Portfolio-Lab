import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/is_active_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late IsActiveApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = IsActiveApplicationUseCase(mockRepo);
  });

  group('IsActiveApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.isApplicationExists(applicationId: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.isApplicationExists(applicationId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.isApplicationExists(applicationId: 1))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.isApplicationExists(applicationId: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
