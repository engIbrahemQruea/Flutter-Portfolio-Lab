import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/data/data_sources/test_type_local_data_source.dart';
import 'package:dvld/features/tests/test_types/data/models/test_type_model.dart';
import 'package:dvld/features/tests/test_types/data/repositories_impl/test_types_repository_impl.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTestTypeLocalDataSource extends Mock
    implements TestTypeLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      TestTypeModel(
        testTypeId: 1,
        testTypeTitle: 'Test',
        testTypeDescription: 'Desc',
        testTypeFees: 10.0,
      ),
    );
  });

  late MockTestTypeLocalDataSource mockDataSource;
  late TestTypesRepositoryImpl repo;

  setUp(() {
    mockDataSource = MockTestTypeLocalDataSource();
    repo = TestTypesRepositoryImpl(mockDataSource);
  });

  group('TestTypesRepositoryImpl', () {
    group('addNewTestType', () {
      test('success', () async {
        final entity = TestTypeEntity(
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );

        when(
          () => mockDataSource.addNewTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenAnswer((_) async => 1);

        final result = await repo.addNewTestType(testTypeEntity: entity);

        expect(result, const Right<Failure, int>(1));
        verify(
          () => mockDataSource.addNewTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = TestTypeEntity(
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );

        when(
          () => mockDataSource.addNewTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(DatabaseQueryException('Insert failed'));

        final result = await repo.addNewTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - DuplicateRecordException', () async {
        final entity = TestTypeEntity(
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );

        when(
          () => mockDataSource.addNewTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(DuplicateRecordException('Duplicate'));

        final result = await repo.addNewTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(
          result.fold((f) => f, (_) => null),
          isA<DuplicateEntryFailure>(),
        );
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = TestTypeEntity(
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );

        when(
          () => mockDataSource.addNewTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.addNewTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = TestTypeEntity(
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );

        when(
          () => mockDataSource.addNewTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(Exception('Unexpected'));

        final result = await repo.addNewTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });

    group('getAllTestTypes', () {
      test('success', () async {
        final model1 = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );
        final model2 = TestTypeModel(
          testTypeId: 2,
          testTypeTitle: 'Written Test',
          testTypeDescription: 'Written exam',
          testTypeFees: 20.0,
        );

        when(
          () => mockDataSource.getAllTestTypes(),
        ).thenAnswer((_) async => [model1, model2]);

        final result = await repo.getAllTestTypes();

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <TestTypeEntity>[], (e) => e);
        expect(entities.length, equals(2));
        expect(entities[0].testTypeId, equals(1));
        expect(entities[1].testTypeId, equals(2));
        expect(entities[0].testTypeTitle, equals('Vision Test'));
        verify(() => mockDataSource.getAllTestTypes()).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('success - empty list', () async {
        when(
          () => mockDataSource.getAllTestTypes(),
        ).thenAnswer((_) async => []);

        final result = await repo.getAllTestTypes();

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <TestTypeEntity>[], (e) => e);
        expect(entities, isEmpty);
        verify(() => mockDataSource.getAllTestTypes()).called(1);
      });

      test('failure', () async {
        when(
          () => mockDataSource.getAllTestTypes(),
        ).thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getAllTestTypes();

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('getTestTypeInfoByID', () {
      test('success', () async {
        final model = TestTypeModel(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision screening',
          testTypeFees: 10.0,
        );

        when(
          () => mockDataSource.getTestTypeById(testTypeId: 1),
        ).thenAnswer((_) async => model);

        final result = await repo.getTestTypeInfoByID(testType: 1);

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.testTypeId, equals(1));
        expect(entity.testTypeTitle, equals('Vision Test'));
        expect(entity.testTypeDescription, equals('Vision screening'));
        verify(() => mockDataSource.getTestTypeById(testTypeId: 1)).called(1);
      });

      test('failure - RecordNotFoundException', () async {
        when(
          () => mockDataSource.getTestTypeById(testTypeId: 1),
        ).thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.getTestTypeInfoByID(testType: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });

      test('failure - DatabaseQueryException', () async {
        when(
          () => mockDataSource.getTestTypeById(testTypeId: 1),
        ).thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getTestTypeInfoByID(testType: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('updateTestType', () {
      test('success', () async {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Updated description',
          testTypeFees: 15.0,
        );

        when(
          () => mockDataSource.updateTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenAnswer((_) async => true);

        final result = await repo.updateTestType(testTypeEntity: entity);

        expect(result, const Right<Failure, bool>(true));
        verify(
          () => mockDataSource.updateTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Updated description',
          testTypeFees: 15.0,
        );

        when(
          () => mockDataSource.updateTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(DatabaseQueryException('Update failed'));

        final result = await repo.updateTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Updated description',
          testTypeFees: 15.0,
        );

        when(
          () => mockDataSource.updateTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.updateTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = TestTypeEntity(
          testTypeId: 1,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Updated description',
          testTypeFees: 15.0,
        );

        when(
          () => mockDataSource.updateTestType(
            testTypeModel: any(named: 'testTypeModel'),
          ),
        ).thenThrow(Exception('Unexpected'));

        final result = await repo.updateTestType(testTypeEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });
  });
}
