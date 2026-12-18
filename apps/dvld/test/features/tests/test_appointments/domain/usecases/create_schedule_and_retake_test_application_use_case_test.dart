import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/param/create_schedule_and_retake_test_application_param.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/create_schedule_and_retake_test_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock implements TestAppointmentsRepository {}

void main() {
  late MockTestAppointmentsRepo mockRepo;
  late CreateScheduleAndRetakeTestApplicationUseCase useCase;

  setUp(() {
    mockRepo = MockTestAppointmentsRepo();
    useCase = CreateScheduleAndRetakeTestApplicationUseCase(mockRepo);
  });

  group('CreateScheduleAndRetakeTestApplicationUseCase', () {
    test('success', () async {
      final params = (localDLApplicationID: 1, personID: 2, testTypeID: 3, paidFees: 100.0, testFees: 50.0, currentUserId: 1, selectedDate: DateTime(2024, 1, 1));
      when(() => mockRepo.createScheduleAndRetakeApplicationTestAppointment(createScAndReTestAppParams: params))
          .thenAnswer((_) async => const Right<Failure, int>(1));
      final result = await useCase(params);
      expect(result, const Right<Failure, int>(1));
      verify(() => mockRepo.createScheduleAndRetakeApplicationTestAppointment(createScAndReTestAppParams: params)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      final params = (localDLApplicationID: 1, personID: 2, testTypeID: 3, paidFees: 100.0, testFees: 50.0, currentUserId: 1, selectedDate: DateTime(2024, 1, 1));
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.createScheduleAndRetakeApplicationTestAppointment(createScAndReTestAppParams: params))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(params);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.createScheduleAndRetakeApplicationTestAppointment(createScAndReTestAppParams: params)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
