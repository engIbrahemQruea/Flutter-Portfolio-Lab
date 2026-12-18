import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/update_special_test_appointment_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock implements TestAppointmentsRepository {}

void main() {
  late MockTestAppointmentsRepo mockRepo;
  late UpdateSpecialTestAppointmentUseCase useCase;

  setUp(() {
    mockRepo = MockTestAppointmentsRepo();
    useCase = UpdateSpecialTestAppointmentUseCase(mockRepo);
  });

  group('UpdateSpecialTestAppointmentUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateSpecialTestAppointment(testAppointmentID: 1, currentUserId: 2, date: any(named: 'date')))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase((testAppointmentID: 1, currentUserId: 2, date: DateTime(2024, 1, 1)));
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.updateSpecialTestAppointment(testAppointmentID: 1, currentUserId: 2, date: any(named: 'date'))).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateSpecialTestAppointment(testAppointmentID: 1, currentUserId: 2, date: any(named: 'date')))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase((testAppointmentID: 1, currentUserId: 2, date: DateTime(2024, 1, 1)));
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.updateSpecialTestAppointment(testAppointmentID: 1, currentUserId: 2, date: any(named: 'date'))).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
