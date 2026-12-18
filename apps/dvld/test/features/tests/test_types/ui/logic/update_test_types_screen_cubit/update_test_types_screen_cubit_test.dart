import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/forms/forms.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/get_test_types_info_by_id_use_case.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/update_test_types_use_case.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/inputs/inputs.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetTestTypesInfoByIDUseCase extends Mock implements GetTestTypesInfoByIDUseCase {}
class MockUpdateTestTypesUseCase extends Mock implements UpdateTestTypesUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(<TestTypeEntity>[]);
    registerFallbackValue(TestTypeEntity(
      testTypeId: 1,
      testTypeTitle: 'Test',
      testTypeDescription: 'Desc',
      testTypeFees: 10.0,
    ));
  });

  late MockGetTestTypesInfoByIDUseCase mockGetUseCase;
  late MockUpdateTestTypesUseCase mockUpdateUseCase;
  late UpdateTestTypesScreenCubit cubit;

  setUp(() {
    mockGetUseCase = MockGetTestTypesInfoByIDUseCase();
    mockUpdateUseCase = MockUpdateTestTypesUseCase();
    cubit = UpdateTestTypesScreenCubit(mockGetUseCase, mockUpdateUseCase);
  });

  tearDown(() {
    cubit.close();
  });

  group('UpdateTestTypesScreenCubit', () {
    group('Initial State', () {
      test('initial state has correct default values', () {
        expect(cubit.state.loadTestTypesStatus, equals(RequestStatus.initial));
        expect(cubit.state.saveButtonStatusTestTypes.saveStatus, equals(RequestStatus.initial));
        expect(cubit.state.testTypeId, isNull);
        expect(cubit.state.testTypeTitle.value, equals(''));
        expect(cubit.state.testTypeDescription.value, equals(''));
        expect(cubit.state.testTypeFee.value, equals(''));
        expect(cubit.state.errorMessage, equals(''));
        expect(cubit.state.isFormValid, isFalse);
      });
    });

    group('loadTestTypeInfoById', () {
      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'emits failure when testTypeId is null',
        build: () {
          return cubit;
        },
        act: (cubit) => cubit.loadTestTypeInfoById(testTypeId: null),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.loadTestTypesStatus,
            'status',
            RequestStatus.failure,
          ).having(
            (s) => s.errorMessage,
            'errorMessage',
            'Invalid Test Type Id',
          ),
        ],
      );

      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'emits [Loading, Success] when use case succeeds',
        build: () {
          when(() => mockGetUseCase.call(1)).thenAnswer((_) async => Right<Failure, TestTypeEntity>(
            TestTypeEntity(
              testTypeId: 1,
              testTypeTitle: 'Vision Test',
              testTypeDescription: 'Vision screening',
              testTypeFees: 10.0,
            ),
          ));
          return cubit;
        },
        act: (cubit) => cubit.loadTestTypeInfoById(testTypeId: 1),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.loadTestTypesStatus,
            'status',
            RequestStatus.loading,
          ),
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.loadTestTypesStatus,
            'status',
            RequestStatus.success,
          ).having(
            (s) => s.testTypeId,
            'testTypeId',
            1,
          ).having(
            (s) => s.testTypeTitle.value,
            'title',
            'Vision Test',
          ).having(
            (s) => s.testTypeDescription.value,
            'description',
            'Vision screening',
          ).having(
            (s) => s.testTypeFee.value,
            'fee',
            '10.0',
          ),
        ],
      );

      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockGetUseCase.call(1)).thenAnswer((_) async => const Left<Failure, TestTypeEntity>(LocalDatabaseFailure('Not found')));
          return cubit;
        },
        act: (cubit) => cubit.loadTestTypeInfoById(testTypeId: 1),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.loadTestTypesStatus,
            'status',
            RequestStatus.loading,
          ),
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.loadTestTypesStatus,
            'status',
            RequestStatus.failure,
          ).having(
            (s) => s.errorMessage,
            'errorMessage',
            'Not found',
          ),
        ],
      );
    });

    group('onChangeTestTypeTitle', () {
      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'updates title input',
        build: () => cubit,
        act: (cubit) => cubit.onChangeTestTypeTitle(testTypeTitle: 'New Title'),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.testTypeTitle.value,
            'title',
            'New Title',
          ),
        ],
      );
    });

    group('onChangeTestTypeDescription', () {
      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'updates description input',
        build: () => cubit,
        act: (cubit) => cubit.onChangeTestTypeDescription(testTypeDescription: 'New Description'),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.testTypeDescription.value,
            'description',
            'New Description',
          ),
        ],
      );
    });

    group('onChangeTestTypeFee', () {
      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'updates fee input',
        build: () => cubit,
        act: (cubit) => cubit.onChangeTestTypeFee(testTypeFee: '25.0'),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.testTypeFee.value,
            'fee',
            '25.0',
          ),
        ],
      );
    });

    group('saveButtonTestType', () {
      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'emits failure when form is invalid (empty fields)',
        build: () => cubit,
        act: (cubit) => cubit.saveButtonTestType(),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.failure,
          ).having(
            (s) => s.saveButtonStatusTestTypes.errorMessage,
            'errorMessage',
            'Please fill all required fields correctly',
          ),
        ],
      );

      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'emits [Loading, Success] when form is valid and update succeeds',
        build: () {
          when(() => mockUpdateUseCase.call(any())).thenAnswer((_) async => const Right<Failure, bool>(true));
          return cubit;
        },
        seed: () => UpdateTestTypesScreenCubitState(
          testTypeId: 1,
          testTypeTitle: TestTypeTitleInput.dirty('Vision Test'),
          testTypeDescription: TestTypeDescriptionInput.dirty('Vision screening'),
          testTypeFee: TestTypeFeesInput.dirty('15.0'),
        ),
        act: (cubit) => cubit.saveButtonTestType(),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.loading,
          ),
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.success,
          ),
        ],
      );

      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'emits [Loading, Failure] when update fails',
        build: () {
          when(() => mockUpdateUseCase.call(any())).thenAnswer((_) async => const Left<Failure, bool>(LocalDatabaseFailure('Update failed')));
          return cubit;
        },
        seed: () => UpdateTestTypesScreenCubitState(
          testTypeId: 1,
          testTypeTitle: TestTypeTitleInput.dirty('Vision Test'),
          testTypeDescription: TestTypeDescriptionInput.dirty('Vision screening'),
          testTypeFee: TestTypeFeesInput.dirty('15.0'),
        ),
        act: (cubit) => cubit.saveButtonTestType(),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.loading,
          ),
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.failure,
          ).having(
            (s) => s.saveButtonStatusTestTypes.errorMessage,
            'errorMessage',
            'Update failed',
          ),
        ],
      );

      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'validates fee format - invalid format fails form',
        build: () => cubit,
        seed: () => UpdateTestTypesScreenCubitState(
          testTypeId: 1,
          testTypeTitle: TestTypeTitleInput.dirty('Vision Test'),
          testTypeDescription: TestTypeDescriptionInput.dirty('Vision screening'),
          testTypeFee: TestTypeFeesInput.dirty('invalid'),
        ),
        act: (cubit) => cubit.saveButtonTestType(),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.failure,
          ),
        ],
      );

      blocTest<UpdateTestTypesScreenCubit, UpdateTestTypesScreenCubitState>(
        'validates negative fee fails form',
        build: () => cubit,
        seed: () => UpdateTestTypesScreenCubitState(
          testTypeId: 1,
          testTypeTitle: TestTypeTitleInput.dirty('Vision Test'),
          testTypeDescription: TestTypeDescriptionInput.dirty('Vision screening'),
          testTypeFee: TestTypeFeesInput.dirty('-5.0'),
        ),
        act: (cubit) => cubit.saveButtonTestType(),
        expect: () => [
          isA<UpdateTestTypesScreenCubitState>().having(
            (s) => s.saveButtonStatusTestTypes.saveStatus,
            'saveStatus',
            RequestStatus.failure,
          ),
        ],
      );
    });
  });
}