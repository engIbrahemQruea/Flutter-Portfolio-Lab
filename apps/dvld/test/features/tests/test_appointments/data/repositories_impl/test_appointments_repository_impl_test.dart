import 'package:dartz/dartz.dart';
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointment_local_data_source.dart';
import 'package:dvld/features/tests/test_appointments/data/models/read_model/test_appointment_item_model.dart';
import 'package:dvld/features/tests/test_appointments/data/models/test_appointment_model.dart';
import 'package:dvld/features/tests/test_appointments/data/repositories_impl/test_appointments_repository_impl.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLocalDataSource extends Mock
    implements TestAppointmentLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      TestAppointmentModel(
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      ),
    );
  });
  late MockLocalDataSource mockDataSource;
  late TestAppointmentsRepositoryImpl repo;

  setUp(() {
    mockDataSource = MockLocalDataSource();
    repo = TestAppointmentsRepositoryImpl(mockDataSource);
  });

  group('TestAppointmentsRepositoryImpl', () {
    test('addNewTestAppointment success', () async {
      final entity = TestAppointmentEntity(
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.addNewTestAppointment(
          testAppointmentModel: any(named: 'testAppointmentModel'),
        ),
      ).thenAnswer((_) async => 1);
      final result = await repo.addNewTestAppointment(
        testAppointmentEntity: entity,
      );
      expect(result, const Right<Failure, int>(1));
      verify(
        () => mockDataSource.addNewTestAppointment(
          testAppointmentModel: any(named: 'testAppointmentModel'),
        ),
      ).called(1);
    });

    test('addNewTestAppointment failure', () async {
      final entity = TestAppointmentEntity(
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.addNewTestAppointment(
          testAppointmentModel: any(named: 'testAppointmentModel'),
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo.addNewTestAppointment(
        testAppointmentEntity: entity,
      );
      expect(result.isLeft(), true);
    });

    test('getLastTestAppointment success', () async {
      final model = TestAppointmentModel(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.getLastTestAppointment(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).thenAnswer((_) async => model);
      final result = await repo.getLastTestAppointment(
        localDLApplicationID: 1,
        testTypeID: 2,
      );
      expect(result.isRight(), true);
      verify(
        () => mockDataSource.getLastTestAppointment(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).called(1);
    });

    test('getLastTestAppointment failure', () async {
      when(
        () => mockDataSource.getLastTestAppointment(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo.getLastTestAppointment(
        localDLApplicationID: 1,
        testTypeID: 2,
      );
      expect(result.isLeft(), true);
    });

    test('getTestAppointmentInfoByID success', () async {
      final model = TestAppointmentModel(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.getTestAppointmentInfoByID(testAppointmentID: 1),
      ).thenAnswer((_) async => model);
      final result = await repo.getTestAppointmentInfoByID(
        testAppointmentID: 1,
      );
      expect(result.isRight(), true);
      verify(
        () => mockDataSource.getTestAppointmentInfoByID(testAppointmentID: 1),
      ).called(1);
    });

    test('getTestAppointmentInfoByID failure', () async {
      when(
        () => mockDataSource.getTestAppointmentInfoByID(testAppointmentID: 1),
      ).thenThrow(Exception('db error'));
      final result = await repo.getTestAppointmentInfoByID(
        testAppointmentID: 1,
      );
      expect(result.isLeft(), true);
    });

    test('getAllTestAppointments success', () async {
      final model = TestAppointmentItemModel(
        testAppointmentID: 1,
        localDrivingLicenseApplicationID: 1,
        personID: 1,
        testTypeTitle: 'Vision',
        className: 'Class A',
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        fullName: 'John Doe',
        isLocked: false,
      );
      when(
        () => mockDataSource.getAllTestAppointments(),
      ).thenAnswer((_) async => [model]);
      final result = await repo.getAllTestAppointments();
      expect(result.isRight(), true);
      verify(() => mockDataSource.getAllTestAppointments()).called(1);
    });

    test('getAllTestAppointments failure', () async {
      when(
        () => mockDataSource.getAllTestAppointments(),
      ).thenThrow(Exception('db error'));
      final result = await repo.getAllTestAppointments();
      expect(result.isLeft(), true);
    });

    test('getApplicationTestAppointmentsPerTestType success', () async {
      final model = TestAppointmentModel(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.getApplicationTestAppointmentsPerTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).thenAnswer((_) async => [model]);
      final result = await repo.getApplicationTestAppointmentsPerTestType(
        localDLApplicationID: 1,
        testTypeID: 2,
      );
      expect(result.isRight(), true);
      verify(
        () => mockDataSource.getApplicationTestAppointmentsPerTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).called(1);
    });

    test('getApplicationTestAppointmentsPerTestType failure', () async {
      when(
        () => mockDataSource.getApplicationTestAppointmentsPerTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo.getApplicationTestAppointmentsPerTestType(
        localDLApplicationID: 1,
        testTypeID: 2,
      );
      expect(result.isLeft(), true);
    });

    test('isThereAnActiveScheduledTest success', () async {
      when(
        () => mockDataSource.isThereAnActiveScheduledTest(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).thenAnswer((_) async => true);
      final result = await repo.isThereAnActiveScheduledTest(
        localDLApplicationID: 1,
        testTypeID: 2,
      );
      expect(result, const Right<Failure, bool>(true));
      verify(
        () => mockDataSource.isThereAnActiveScheduledTest(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).called(1);
    });

    test('isThereAnActiveScheduledTest failure', () async {
      when(
        () => mockDataSource.isThereAnActiveScheduledTest(
          localDLApplicationID: 1,
          testTypeID: 2,
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo.isThereAnActiveScheduledTest(
        localDLApplicationID: 1,
        testTypeID: 2,
      );
      expect(result.isLeft(), true);
    });

    test('updateTestAppointment success', () async {
      final entity = TestAppointmentEntity(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.updateTestAppointment(
          testAppointmentModel: any(named: 'testAppointmentModel'),
        ),
      ).thenAnswer((_) async => 1);
      final result = await repo.updateTestAppointment(
        testAppointmentEntity: entity,
      );
      expect(result, const Right<Failure, int>(1));
      verify(
        () => mockDataSource.updateTestAppointment(
          testAppointmentModel: any(named: 'testAppointmentModel'),
        ),
      ).called(1);
    });

    test('updateTestAppointment failure', () async {
      final entity = TestAppointmentEntity(
        testAppointmentID: TestAppointmentId(1),
        appointmentDate: DateTime(2024, 1, 1),
        paidFees: 100,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(1),
        createdByUserID: UserId(1),
      );
      when(
        () => mockDataSource.updateTestAppointment(
          testAppointmentModel: any(named: 'testAppointmentModel'),
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo.updateTestAppointment(
        testAppointmentEntity: entity,
      );
      expect(result.isLeft(), true);
    });

    test('updateSpecialTestAppointment success', () async {
      when(
        () => mockDataSource.updateSpecialTestAppointment(
          testAppointmentID: 1,
          currentUserId: 2,
          date: any(named: 'date'),
        ),
      ).thenAnswer((_) async => true);
      final result = await repo.updateSpecialTestAppointment(
        testAppointmentID: 1,
        currentUserId: 2,
        date: DateTime(2024, 1, 1),
      );
      expect(result, const Right<Failure, bool>(true));
      verify(
        () => mockDataSource.updateSpecialTestAppointment(
          testAppointmentID: 1,
          currentUserId: 2,
          date: any(named: 'date'),
        ),
      ).called(1);
    });

    test('updateSpecialTestAppointment failure', () async {
      when(
        () => mockDataSource.updateSpecialTestAppointment(
          testAppointmentID: 1,
          currentUserId: 2,
          date: any(named: 'date'),
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo.updateSpecialTestAppointment(
        testAppointmentID: 1,
        currentUserId: 2,
        date: DateTime(2024, 1, 1),
      );
      expect(result.isLeft(), true);
    });

    test('createScheduleAndRetakeApplicationTestAppointment success', () async {
      final params = (
        localDLApplicationID: 1,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 1,
        selectedDate: DateTime(2024, 1, 1),
      );
      when(
        () => mockDataSource.createScheduleAndRetakeApplicationTestAppointment(
          createdTestAppParams: params,
        ),
      ).thenAnswer((_) async => 1);
      final result = await repo
          .createScheduleAndRetakeApplicationTestAppointment(
            createScAndReTestAppParams: params,
          );
      expect(result, const Right<Failure, int>(1));
      verify(
        () => mockDataSource.createScheduleAndRetakeApplicationTestAppointment(
          createdTestAppParams: params,
        ),
      ).called(1);
    });

    test('createScheduleAndRetakeApplicationTestAppointment failure', () async {
      final params = (
        localDLApplicationID: 1,
        personID: 2,
        testTypeID: 3,
        paidFees: 100.0,
        testFees: 50.0,
        currentUserId: 1,
        selectedDate: DateTime(2024, 1, 1),
      );
      when(
        () => mockDataSource.createScheduleAndRetakeApplicationTestAppointment(
          createdTestAppParams: params,
        ),
      ).thenThrow(Exception('db error'));
      final result = await repo
          .createScheduleAndRetakeApplicationTestAppointment(
            createScAndReTestAppParams: params,
          );
      expect(result.isLeft(), true);
    });
  });
}
