import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/update_test_appointment_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock implements TestAppointmentsRepository {}

void main() {
  late MockTestAppointmentsRepo mockRepo;
  late UpdateTestAppointmentUseCase useCase;
  late TestAppointmentEntity entity;

  setUp(() {
    mockRepo = MockTestAppointmentsRepo();
    useCase = UpdateTestAppointmentUseCase(mockRepo);
    entity = TestAppointmentEntity(
      appointmentDate: DateTime(2024, 1, 1),
      paidFees: 100,
      isLocked: false,
      testTypeID: TestTypeId(1),
      localDrLiApplicationID: LocalLicenseAppId(1),
      createdByUserID: UserId(1),
    );
  });

  group('UpdateTestAppointmentUseCase', () {
    test('success', () async {
      when(() => mockRepo.updateTestAppointment(testAppointmentEntity: entity))
          .thenAnswer((_) async => const Right<Failure, int>(1));
      final result = await useCase(entity);
      expect(result, const Right<Failure, int>(1));
      verify(() => mockRepo.updateTestAppointment(testAppointmentEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.updateTestAppointment(testAppointmentEntity: entity))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase(entity);
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.updateTestAppointment(testAppointmentEntity: entity)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
