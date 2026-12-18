import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_last_test_by_person_id_and_test_type_id_and_license_class_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestRepository extends Mock implements TestRepository {}

void main() {
  late MockTestRepository mockRepo;
  late GetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase useCase;
  late TestEntity entity;

  setUp(() {
    mockRepo = MockTestRepository();
    useCase = GetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase(mockRepo);
    entity = TestEntity(
      testID: 1,
      testAppointmentId: 2,
      testResult: TestResult.pass,
      notes: 'Test notes',
      createdByUserId: 1,
    );
  });

  group('GetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase', () {
    test('success', () async {
      when(() => mockRepo.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
            personID: 1,
            testTypeID: 2,
            licenseClassID: 3,
          ))
          .thenAnswer((_) async => Right<Failure, TestEntity>(entity));
      final result = await useCase((personID: 1, testTypeID: 2, licenseClassID: 3));
      expect(result, Right<Failure, TestEntity>(entity));
      verify(() => mockRepo.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
            personID: 1,
            testTypeID: 2,
            licenseClassID: 3,
          )).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
            personID: 1,
            testTypeID: 2,
            licenseClassID: 3,
          ))
          .thenAnswer((_) async => const Left<Failure, TestEntity>(failure));
      final result = await useCase((personID: 1, testTypeID: 2, licenseClassID: 3));
      expect(result, const Left<Failure, TestEntity>(failure));
      verify(() => mockRepo.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
            personID: 1,
            testTypeID: 2,
            licenseClassID: 3,
          )).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
