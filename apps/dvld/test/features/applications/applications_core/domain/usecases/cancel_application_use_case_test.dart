import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/cancel_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late CancelApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = CancelApplicationUseCase(mockRepo);
  });

  group('CancelApplicationUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.cancelled.value))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.cancelled.value)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.cancelled.value))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateApplicationStatus(applicationId: 1, newStatus: ApplicationStatus.cancelled.value)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
