import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/get_all_test_types_use_case.dart';
import 'package:dvld/features/tests/test_types/ui/logic/test_types_screen_cubit/test_types_screen_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllTestTypesUseCase extends Mock implements GetAllTestTypesUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(<TestTypeEntity>[]);
  });

  late MockGetAllTestTypesUseCase mockUseCase;
  late TestTypesScreenCubit cubit;

  setUp(() {
    mockUseCase = MockGetAllTestTypesUseCase();
    cubit = TestTypesScreenCubit(mockUseCase);
  });

  tearDown(() {
    cubit.close();
  });

  group('TestTypesScreenCubit', () {
    group('Initial State', () {
      test('initial state is TestTypesScreenCubitInitial', () {
        expect(cubit.state, isA<TestTypesScreenCubitInitial>());
      });
    });

    group('getAllTestTypes', () {
      blocTest<TestTypesScreenCubit, TestTypesScreenCubitState>(
        'emits [Loading, Success] when use case succeeds',
        build: () {
          when(() => mockUseCase.call()).thenAnswer((_) async => const Right<Failure, List<TestTypeEntity>>([]));
          return cubit;
        },
        act: (cubit) => cubit.getAllTestTypes(),
        expect: () => [
          isA<TestTypesScreenCubitLoading>(),
          isA<TestTypesScreenCubitSuccess>(),
        ],
      );

      blocTest<TestTypesScreenCubit, TestTypesScreenCubitState>(
        'emits [Loading, Success] with test types list when use case returns data',
        build: () {
          final testTypes = [
            TestTypeEntity(
              testTypeId: 1,
              testTypeTitle: 'Vision Test',
              testTypeDescription: 'Vision screening',
              testTypeFees: 10.0,
            ),
            TestTypeEntity(
              testTypeId: 2,
              testTypeTitle: 'Written Test',
              testTypeDescription: 'Written exam',
              testTypeFees: 20.0,
            ),
          ];
          when(() => mockUseCase.call()).thenAnswer((_) async => Right<Failure, List<TestTypeEntity>>(testTypes));
          return cubit;
        },
        act: (cubit) => cubit.getAllTestTypes(),
        expect: () => [
          isA<TestTypesScreenCubitLoading>(),
          isA<TestTypesScreenCubitSuccess>().having((s) => s.testTypesList.length, 'length', 2),
        ],
      );

      blocTest<TestTypesScreenCubit, TestTypesScreenCubitState>(
        'emits [Loading, Failure] when use case fails',
        build: () {
          when(() => mockUseCase.call()).thenAnswer((_) async => const Left<Failure, List<TestTypeEntity>>(LocalDatabaseFailure('Database error')));
          return cubit;
        },
        act: (cubit) => cubit.getAllTestTypes(),
        expect: () => [
          isA<TestTypesScreenCubitLoading>(),
          isA<TestTypesScreenCubitFailure>().having((s) => s.errorMessage, 'message', 'Database error'),
        ],
      );
    });
  });
}