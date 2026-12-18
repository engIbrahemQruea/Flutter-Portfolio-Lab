import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/get_last_test_appointment_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock implements TestAppointmentsRepository {}

void main() {
  late MockTestAppointmentsRepo mockRepo;
  late GetLastTestAppointmentUseCase useCase;
  late TestAppointmentEntity entity;

  setUp(() {
    mockRepo = MockTestAppointmentsRepo();
    useCase = GetLastTestAppointmentUseCase(mockRepo);
    entity = TestAppointmentEntity(
      appointmentDate: DateTime(2024, 1, 1),
      paidFees: 100,
      isLocked: false,
      testTypeID: TestTypeId(1),
      localDrLiApplicationID: LocalLicenseAppId(1),
      createdByUserID: UserId(1),
    );
  });

  group('GetLastTestAppointmentUseCase', () {
    test('success', () async {
      when(() => mockRepo.getLastTestAppointment(localDLApplicationID: 1, testTypeID: 2))
          .thenAnswer((_) async => Right<Failure, TestAppointmentEntity>(entity));
      final result = await useCase((localDLApplicationID: 1, testTypeID: 2));
      expect(result, Right<Failure, TestAppointmentEntity>(entity));
      verify(() => mockRepo.getLastTestAppointment(localDLApplicationID: 1, testTypeID: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getLastTestAppointment(localDLApplicationID: 1, testTypeID: 2))
          .thenAnswer((_) async => const Left<Failure, TestAppointmentEntity>(failure));
      final result = await useCase((localDLApplicationID: 1, testTypeID: 2));
      expect(result, const Left<Failure, TestAppointmentEntity>(failure));
      verify(() => mockRepo.getLastTestAppointment(localDLApplicationID: 1, testTypeID: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
