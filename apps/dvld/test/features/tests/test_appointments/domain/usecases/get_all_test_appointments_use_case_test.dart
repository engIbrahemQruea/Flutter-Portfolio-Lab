import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/read_entities/test_appointment_item_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/get_all_test_appointments_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepo extends Mock implements TestAppointmentsRepository {}

void main() {
  late MockTestAppointmentsRepo mockRepo;
  late GetAllTestAppointmentsUseCase useCase;

  setUp(() {
    mockRepo = MockTestAppointmentsRepo();
    useCase = GetAllTestAppointmentsUseCase(mockRepo);
  });

  group('GetAllTestAppointmentsUseCase', () {
    test('success', () async {
      const list = <TestAppointmentItemEntity>[];
      when(() => mockRepo.getAllTestAppointments())
          .thenAnswer((_) async => const Right<Failure, List<TestAppointmentItemEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<TestAppointmentItemEntity>>(list));
      verify(() => mockRepo.getAllTestAppointments()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllTestAppointments())
          .thenAnswer((_) async => const Left<Failure, List<TestAppointmentItemEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<TestAppointmentItemEntity>>(failure));
      verify(() => mockRepo.getAllTestAppointments()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
