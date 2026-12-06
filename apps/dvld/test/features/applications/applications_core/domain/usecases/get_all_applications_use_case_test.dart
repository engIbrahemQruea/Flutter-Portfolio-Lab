import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_all_applications_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

void main() {
  late MockApplicationsRepository mockRepo;
  late GetAllApplicationsUseCase useCase;

  setUp(() {
    mockRepo = MockApplicationsRepository();
    useCase = GetAllApplicationsUseCase(mockRepo);
  });

  group('GetAllApplicationsUseCase', () {
    test('success', () async {
      const list = <ApplicationEntity>[];
      when(() => mockRepo.getAllApplications())
          .thenAnswer((_) async => const Right<Failure, List<ApplicationEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<ApplicationEntity>>(list));
      verify(() => mockRepo.getAllApplications()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllApplications())
          .thenAnswer((_) async => const Left<Failure, List<ApplicationEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<ApplicationEntity>>(failure));
      verify(() => mockRepo.getAllApplications()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
