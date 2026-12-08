import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/forms/forms.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/read_entities/test_appointment_item_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/can_preschedule_test_use_case.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/get_all_test_appointments_use_case.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/get_application_test_appointments_per_test_type_use_case.dart';
import 'package:dvld/features/tests/test_appointments/ui/logic/test_appointments_list/test_appointments_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllTestAppointmentsUseCase extends Mock implements GetAllTestAppointmentsUseCase {}
class MockGetAppTestAppointmentsPerTestTypeUseCase extends Mock implements GetApplicationTestAppointmentsPerTestTypeUseCase {}
class MockCanPrescheduleTestUseCase extends Mock implements CanPrescheduleTestUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(<TestAppointmentItemEntity>[]);
    registerFallbackValue(<TestAppointmentEntity>[]);
  });

  late MockGetAllTestAppointmentsUseCase mockGetAll;
  late MockGetAppTestAppointmentsPerTestTypeUseCase mockGetPerType;
  late MockCanPrescheduleTestUseCase mockCanPreschedule;
  late TestAppointmentsListCubit cubit;

  setUp(() {
    mockGetAll = MockGetAllTestAppointmentsUseCase();
    mockGetPerType = MockGetAppTestAppointmentsPerTestTypeUseCase();
    mockCanPreschedule = MockCanPrescheduleTestUseCase();
    cubit = TestAppointmentsListCubit(mockGetAll, mockGetPerType, mockCanPreschedule);
  });

  tearDown(() {
    cubit.close();
  });

  group('TestAppointmentsListCubit', () {
    group('getAllTestAppointments', () {
      blocTest<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
        'emits loading then success with items',
        build: () {
          when(() => mockGetAll.call()).thenAnswer((_) async => const Right<Failure, List<TestAppointmentItemEntity>>([]));
          return cubit;
        },
        act: (cubit) => cubit.getAllTestAppointments(),
        expect: () => [
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.loading),
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.success),
        ],
      );

      blocTest<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
        'emits loading then failure on error',
        build: () {
          when(() => mockGetAll.call()).thenAnswer((_) async => const Left<Failure, List<TestAppointmentItemEntity>>(LocalDatabaseFailure()));
          return cubit;
        },
        act: (cubit) => cubit.getAllTestAppointments(),
        expect: () => [
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.loading),
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.failure),
        ],
      );
    });

    group('getTestAppointmentsPerTestType', () {
      blocTest<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
        'emits loading then success with appointments',
        build: () {
          when(() => mockGetPerType.call((localDLApplicationID: 1, testTypeID: 2)))
              .thenAnswer((_) async => const Right<Failure, List<TestAppointmentEntity>>([]));
          return cubit;
        },
        act: (cubit) => cubit.getTestAppointmentsPerTestType(localDLapplicationID: 1, testTypeID: 2),
        expect: () => [
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.loading),
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.success),
        ],
      );

      blocTest<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
        'emits loading then failure on error',
        build: () {
          when(() => mockGetPerType.call((localDLApplicationID: 1, testTypeID: 2)))
              .thenAnswer((_) async => const Left<Failure, List<TestAppointmentEntity>>(LocalDatabaseFailure()));
          return cubit;
        },
        act: (cubit) => cubit.getTestAppointmentsPerTestType(localDLapplicationID: 1, testTypeID: 2),
        expect: () => [
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.loading),
          isA<TestAppointmentsListCubitState>().having((s) => s.testAppointmentState, 'state', RequestStatus.failure),
        ],
      );
    });

    group('canPrescheduleTest', () {
      blocTest<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
        'emits loading then success',
        build: () {
          when(() => mockCanPreschedule.call(testTypeId: 1, localDlApplicationId: 2, personID: 3))
              .thenAnswer((_) async => const Right<Failure, bool>(true));
          return cubit;
        },
        act: (cubit) => cubit.canPrescheduleTest(testTypeId: 1, localDlApplicationId: 2, personID: 3),
        expect: () => [
          isA<TestAppointmentsListCubitState>().having((s) => s.canPrescheduleTestStatus, 'status', CanPrescheduleTestStatus.loading),
          isA<TestAppointmentsListCubitState>().having((s) => s.canPrescheduleTestStatus, 'status', CanPrescheduleTestStatus.success),
        ],
      );

      blocTest<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
        'emits loading then failure on error',
        build: () {
          when(() => mockCanPreschedule.call(testTypeId: 1, localDlApplicationId: 2, personID: 3))
              .thenAnswer((_) async => const Left<Failure, bool>(LocalDatabaseFailure()));
          return cubit;
        },
        act: (cubit) => cubit.canPrescheduleTest(testTypeId: 1, localDlApplicationId: 2, personID: 3),
        expect: () => [
          isA<TestAppointmentsListCubitState>().having((s) => s.canPrescheduleTestStatus, 'status', CanPrescheduleTestStatus.loading),
          isA<TestAppointmentsListCubitState>().having((s) => s.canPrescheduleTestStatus, 'status', CanPrescheduleTestStatus.failure),
        ],
      );
    });
  });
}