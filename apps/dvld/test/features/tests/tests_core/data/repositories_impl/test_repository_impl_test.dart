import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/tests_core/data/data_sources/test_local_data_source.dart';
import 'package:dvld/features/tests/tests_core/data/models/test_model.dart';
import 'package:dvld/features/tests/tests_core/data/repositories_impl/test_repository_impl.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestLocalDataSource extends Mock implements TestLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(TestModel(
      testAppointmentId: 1,
      testResult: TestResult.pass,
      createdByUserId: 1,
    ));
  });

  late MockTestLocalDataSource mockDataSource;
  late TestRepositoryImpl repo;

  setUp(() {
    mockDataSource = MockTestLocalDataSource();
    repo = TestRepositoryImpl(mockDataSource);
  });

  group('TestRepositoryImpl', () {
    group('addNewTest', () {
      test('success', () async {
        final entity = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        when(() => mockDataSource.addNewTest(testModel: any(named: 'testModel')))
            .thenAnswer((_) async => 1);

        final result = await repo.addNewTest(testEntity: entity);

        expect(result, const Right<Failure, int>(1));
        verify(() => mockDataSource.addNewTest(testModel: any(named: 'testModel'))).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        when(() => mockDataSource.addNewTest(testModel: any(named: 'testModel')))
            .thenThrow(DatabaseQueryException('Insert failed'));

        final result = await repo.addNewTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - DuplicateRecordException', () async {
        final entity = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        when(() => mockDataSource.addNewTest(testModel: any(named: 'testModel')))
            .thenThrow(DuplicateRecordException('Duplicate'));

        final result = await repo.addNewTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<DuplicateEntryFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        when(() => mockDataSource.addNewTest(testModel: any(named: 'testModel')))
            .thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.addNewTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = TestEntity(
          testAppointmentId: 1,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );

        when(() => mockDataSource.addNewTest(testModel: any(named: 'testModel')))
            .thenThrow(Exception('Unexpected'));

        final result = await repo.addNewTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });

    group('getAllTests', () {
      test('success', () async {
        final model1 = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          createdByUserId: 1,
        );
        final model2 = TestModel(
          testID: 3,
          testAppointmentId: 4,
          testResult: TestResult.fail,
          createdByUserId: 1,
        );

        when(() => mockDataSource.getAllTests())
            .thenAnswer((_) async => [model1, model2]);

        final result = await repo.getAllTests();

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <TestEntity>[], (e) => e);
        expect(entities.length, equals(2));
        expect(entities[0].testID, equals(1));
        expect(entities[1].testID, equals(3));
        verify(() => mockDataSource.getAllTests()).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('success - empty list', () async {
        when(() => mockDataSource.getAllTests())
            .thenAnswer((_) async => []);

        final result = await repo.getAllTests();

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <TestEntity>[], (e) => e);
        expect(entities, isEmpty);
        verify(() => mockDataSource.getAllTests()).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.getAllTests())
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getAllTests();

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('getTestIDByTestAppointmentID', () {
      test('success', () async {
        when(() => mockDataSource.getTestIDByTestAppointmentID(testAppointmentID: 1))
            .thenAnswer((_) async => 5);

        final result = await repo.getTestIDByTestAppointmentID(testAppointmentID: 1);

        expect(result, const Right<Failure, int>(5));
        verify(() => mockDataSource.getTestIDByTestAppointmentID(testAppointmentID: 1)).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.getTestIDByTestAppointmentID(testAppointmentID: 1))
            .thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.getTestIDByTestAppointmentID(testAppointmentID: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });
    });

    group('getLastTestByPersonIDAndTestTypeIDAndLicenseClassID', () {
      test('success', () async {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test notes',
          createdByUserId: 1,
        );

        when(() => mockDataSource.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
              personID: 1,
              testTypeID: 2,
              licenseClassID: 3,
            ))
            .thenAnswer((_) async => model);

        final result = await repo.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
          personID: 1,
          testTypeID: 2,
          licenseClassID: 3,
        );

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.testID, equals(1));
        expect(entity.testAppointmentId, equals(2));
        expect(entity.testResult, equals(TestResult.pass));
        verify(() => mockDataSource.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
              personID: 1,
              testTypeID: 2,
              licenseClassID: 3,
            )).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
              personID: 1,
              testTypeID: 2,
              licenseClassID: 3,
            ))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getLastTestByPersonIDAndTestTypeIDAndLicenseClassID(
          personID: 1,
          testTypeID: 2,
          licenseClassID: 3,
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('getPassedTestsCountByLocalDLApplicationID', () {
      test('success', () async {
        when(() => mockDataSource.getPassedTestsCountByLocalDLApplicationID(
              localDLApplicationID: 1,
            ))
            .thenAnswer((_) async => 5);

        final result = await repo.getPassedTestsCountByLocalDLApplicationID(
          localDLApplicationID: 1,
        );

        expect(result, const Right<Failure, int>(5));
        verify(() => mockDataSource.getPassedTestsCountByLocalDLApplicationID(
              localDLApplicationID: 1,
            )).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.getPassedTestsCountByLocalDLApplicationID(
              localDLApplicationID: 1,
            ))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getPassedTestsCountByLocalDLApplicationID(
          localDLApplicationID: 1,
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('getTestInfoByID', () {
      test('success', () async {
        final model = TestModel(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Test notes',
          createdByUserId: 1,
        );

        when(() => mockDataSource.getTestInfoByID(testID: 1))
            .thenAnswer((_) async => model);

        final result = await repo.getTestInfoByID(testID: 1);

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.testID, equals(1));
        expect(entity.testAppointmentId, equals(2));
        expect(entity.testResult, equals(TestResult.pass));
        verify(() => mockDataSource.getTestInfoByID(testID: 1)).called(1);
      });

      test('failure - RecordNotFoundException', () async {
        when(() => mockDataSource.getTestInfoByID(testID: 1))
            .thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.getTestInfoByID(testID: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });

      test('failure - DatabaseQueryException', () async {
        when(() => mockDataSource.getTestInfoByID(testID: 1))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getTestInfoByID(testID: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('getTotalTrialsPerTest', () {
      test('success', () async {
        when(() => mockDataSource.getTotalTrialsPerTest(
              testID: 1,
              localDLApplicationID: 2,
            ))
            .thenAnswer((_) async => 3);

        final result = await repo.getTotalTrialsPerTest(
          testID: 1,
          localDLApplicationID: 2,
        );

        expect(result, const Right<Failure, int>(3));
        verify(() => mockDataSource.getTotalTrialsPerTest(
              testID: 1,
              localDLApplicationID: 2,
            )).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.getTotalTrialsPerTest(
              testID: 1,
              localDLApplicationID: 2,
            ))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getTotalTrialsPerTest(
          testID: 1,
          localDLApplicationID: 2,
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('doesPassTestType', () {
      test('success - true', () async {
        when(() => mockDataSource.doesPassTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            ))
            .thenAnswer((_) async => true);

        final result = await repo.doesPassTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        );

        expect(result, const Right<Failure, bool>(true));
        verify(() => mockDataSource.doesPassTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            )).called(1);
      });

      test('success - false', () async {
        when(() => mockDataSource.doesPassTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            ))
            .thenAnswer((_) async => false);

        final result = await repo.doesPassTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        );

        expect(result, const Right<Failure, bool>(false));
      });

      test('failure', () async {
        when(() => mockDataSource.doesPassTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            ))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.doesPassTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('doesAttendTestType', () {
      test('success - true', () async {
        when(() => mockDataSource.doesAttendTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            ))
            .thenAnswer((_) async => true);

        final result = await repo.doesAttendTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        );

        expect(result, const Right<Failure, bool>(true));
        verify(() => mockDataSource.doesAttendTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            )).called(1);
      });

      test('success - false', () async {
        when(() => mockDataSource.doesAttendTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            ))
            .thenAnswer((_) async => false);

        final result = await repo.doesAttendTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        );

        expect(result, const Right<Failure, bool>(false));
      });

      test('failure', () async {
        when(() => mockDataSource.doesAttendTestType(
              localDLApplicationID: 1,
              testTypeID: 2,
            ))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.doesAttendTestType(
          localDLApplicationID: 1,
          testTypeID: 2,
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('updateTest', () {
      test('success', () async {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Updated notes',
          createdByUserId: 1,
        );

        when(() => mockDataSource.updateTest(testModel: any(named: 'testModel')))
            .thenAnswer((_) async => true);

        final result = await repo.updateTest(testEntity: entity);

        expect(result, const Right<Failure, bool>(true));
        verify(() => mockDataSource.updateTest(testModel: any(named: 'testModel'))).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Updated notes',
          createdByUserId: 1,
        );

        when(() => mockDataSource.updateTest(testModel: any(named: 'testModel')))
            .thenThrow(DatabaseQueryException('Update failed'));

        final result = await repo.updateTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Updated notes',
          createdByUserId: 1,
        );

        when(() => mockDataSource.updateTest(testModel: any(named: 'testModel')))
            .thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.updateTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = TestEntity(
          testID: 1,
          testAppointmentId: 2,
          testResult: TestResult.pass,
          notes: 'Updated notes',
          createdByUserId: 1,
        );

        when(() => mockDataSource.updateTest(testModel: any(named: 'testModel')))
            .thenThrow(Exception('Unexpected'));

        final result = await repo.updateTest(testEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });
  });
}
