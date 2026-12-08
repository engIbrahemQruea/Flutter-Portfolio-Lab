import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/get_application_test_appointments_per_test_type_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock implements TestAppointmentsRepository {}

void main() {
  late MockTestAppointmentsRepo mockRepo;
  late GetApplicationTestAppointmentsPerTestTypeUseCase useCase;

  setUp(() {
    mockRepo = MockTestAppointmentsRepo();
    useCase = GetApplicationTestAppointmentsPerTestTypeUseCase(mockRepo);
  });

  group('GetApplicationTestAppointmentsPerTestTypeUseCase', () {
    test('success', () async {
      const list = <TestAppointmentEntity>[];
      when(() => mockRepo.getApplicationTestAppointmentsPerTestType(localDLApplicationID: 1, testTypeID: 2))
          .thenAnswer((_) async => const Right<Failure, List<TestAppointmentEntity>>(list));
      final result = await useCase((localDLApplicationID: 1, testTypeID: 2));
      expect(result, const Right<Failure, List<TestAppointmentEntity>>(list));
      verify(() => mockRepo.getApplicationTestAppointmentsPerTestType(localDLApplicationID: 1, testTypeID: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getApplicationTestAppointmentsPerTestType(localDLApplicationID: 1, testTypeID: 2))
          .thenAnswer((_) async => const Left<Failure, List<TestAppointmentEntity>>(failure));
      final result = await useCase((localDLApplicationID: 1, testTypeID: 2));
      expect(result, const Left<Failure, List<TestAppointmentEntity>>(failure));
      verify(() => mockRepo.getApplicationTestAppointmentsPerTestType(localDLApplicationID: 1, testTypeID: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
