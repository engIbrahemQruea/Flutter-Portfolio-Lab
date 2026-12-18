import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/set_complete_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late SetCompleteApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = SetCompleteApplicationUseCase(mockRepo);
  });

  group('SetCompleteApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.completed.value))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.completed.value)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.completed.value))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.completed.value)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
