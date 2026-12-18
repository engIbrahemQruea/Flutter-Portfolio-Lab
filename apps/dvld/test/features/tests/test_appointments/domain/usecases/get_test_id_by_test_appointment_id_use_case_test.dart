import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/get_test_id_by_test_appointment_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepo extends Mock implements TestRepository {}

void main() {
  late MockTestRepo mockRepo;
  late GetTestIdByTestAppointmentIdUseCase useCase;

  setUp(() {
    mockRepo = MockTestRepo();
    useCase = GetTestIdByTestAppointmentIdUseCase(mockRepo);
  });

  group('GetTestIdByTestAppointmentIdUseCase', () {
    test('success', () async {
      when(() => mockRepo.getTestIDByTestAppointmentID(testAppointmentID: 1))
          .thenAnswer((_) async => const Right<Failure, int>(5));
      final result = await useCase(1);
      expect(result, const Right<Failure, int>(5));
      verify(() => mockRepo.getTestIDByTestAppointmentID(testAppointmentID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getTestIDByTestAppointmentID(testAppointmentID: 1))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.getTestIDByTestAppointmentID(testAppointmentID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
