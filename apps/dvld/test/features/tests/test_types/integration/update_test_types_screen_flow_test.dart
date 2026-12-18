import 'dart:async';

import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/tests/test_types/data/data_sources/test_type_local_data_source.dart';
import 'package:dvld/features/tests/test_types/data/models/test_type_model.dart';
import 'package:dvld/features/tests/test_types/data/repositories_impl/test_types_repository_impl.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/get_test_types_info_by_id_use_case.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/update_test_types_use_case.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:dvld/features/tests/test_types/ui/screens/update_test_types_screen.dart';
import 'package:dvld/features/tests/test_types/ui/widgets/index_test_types_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockTestTypeLocalDataSource extends Mock
    implements TestTypeLocalDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockTestTypeLocalDataSource mockDataSource;

  const tTestTypeId = 1;
  const tTestTypeModel = TestTypeModel(
    testTypeId: tTestTypeId,
    testTypeTitle: 'Vision Test',
    testTypeDescription: 'This assesses the applicant visual acuity.',
    testTypeFees: 10.0,
  );

  setUpAll(() {
    registerFallbackValue(tTestTypeModel);
  });

  setUp(() async {
    mockDataSource = MockTestTypeLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<TestTypeLocalDataSource>(mockDataSource);

    di.getIt.registerLazySingleton<TestTypesRepository>(
      () => TestTypesRepositoryImpl(di.getIt<TestTypeLocalDataSource>()),
    );
    di.getIt.registerLazySingleton<GetTestTypesInfoByIDUseCase>(
      () => GetTestTypesInfoByIDUseCase(di.getIt<TestTypesRepository>()),
    );
    di.getIt.registerLazySingleton<UpdateTestTypesUseCase>(
      () => UpdateTestTypesUseCase(di.getIt<TestTypesRepository>()),
    );
    di.getIt.registerFactory<UpdateTestTypesScreenCubit>(
      () => UpdateTestTypesScreenCubit(
        di.getIt<GetTestTypesInfoByIDUseCase>(),
        di.getIt<UpdateTestTypesUseCase>(),
      ),
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  GoRouter buildDirectRouter({required String initialLocation}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: DRoutes.updateTestTypesScreen,
          name: DRoutes.updateTestTypesScreen,
          builder: (context, state) {
            final testTypeIdString = state.uri.queryParameters['testTypeId'];
            final testTypeIdInt = testTypeIdString == null
                ? null
                : int.parse(testTypeIdString);
            return BlocProvider(
              create: (context) =>
                  di.getIt<UpdateTestTypesScreenCubit>()
                    ..loadTestTypeInfoById(testTypeId: testTypeIdInt),
              child: const UpdateTestTypesScreen(),
            );
          },
        ),
      ],
    );
  }

  Future<void> pumpDirectScreen(
    WidgetTester tester, {
    int? testTypeId = tTestTypeId,
  }) async {
    final location = testTypeId == null
        ? DRoutes.updateTestTypesScreen
        : '${DRoutes.updateTestTypesScreen}?testTypeId=$testTypeId';
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: buildDirectRouter(initialLocation: location),
        theme: ThemeData.light(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder textFieldFor(Type widgetType) => find.descendant(
    of: find.byType(widgetType),
    matching: find.byType(TextFormField),
  );

  group('UpdateTestTypesScreen - Feature Integration Tests', () {
    group('Happy Path - Load, Edit & Save', () {
      testWidgets(
        'Loads test type info, edits fields, saves via DataSource, and shows success dialog',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getTestTypeById(testTypeId: tTestTypeId),
          ).thenAnswer((_) async => tTestTypeModel);

          final saveCompleter = Completer<bool>();
          when(
            () => mockDataSource.updateTestType(
              testTypeModel: any(named: 'testTypeModel'),
            ),
          ).thenAnswer((_) => saveCompleter.future);

          await pumpDirectScreen(tester);

          expect(find.byType(UpdateTestTypesScreen), findsOneWidget);
          expect(find.text('Update Test Types'), findsOneWidget);

          final idField = tester.widget<TextFormField>(
            textFieldFor(TestTypeIdTextFieldWidget),
          );
          final titleField = tester.widget<TextFormField>(
            textFieldFor(TestTypeTitleTextFieldWidget),
          );
          final descField = tester.widget<TextFormField>(
            textFieldFor(TestTypeDescriptionTextFieldWidget),
          );
          final feeField = tester.widget<TextFormField>(
            textFieldFor(TestTypeFeeTextFieldWidget),
          );

          expect(idField.controller?.text, '1');
          expect(titleField.controller?.text, 'Vision Test');
          expect(
            descField.controller?.text,
            'This assesses the applicant visual acuity.',
          );
          expect(feeField.controller?.text, '10.0');

          await tester.enterText(
            textFieldFor(TestTypeTitleTextFieldWidget),
            'Advanced Vision Test',
          );
          await tester.enterText(
            textFieldFor(TestTypeDescriptionTextFieldWidget),
            'Updated visual acuity and color perception test.',
          );
          await tester.enterText(
            textFieldFor(TestTypeFeeTextFieldWidget),
            '25.5',
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save'));
          await tester.pump();

          expect(find.text('Loading ...'), findsOneWidget);

          saveCompleter.complete(true);
          await tester.pumpAndSettle();

          expect(find.text('Loading ...'), findsNothing);
          expect(find.text('Success'), findsOneWidget);
          expect(find.text('Updated Test Type Successfully'), findsOneWidget);

          await tester.tap(find.text('Ok'));
          await tester.pumpAndSettle();

          expect(find.text('Success'), findsNothing);

          verify(
            () => mockDataSource.getTestTypeById(testTypeId: tTestTypeId),
          ).called(1);
          verify(
            () => mockDataSource.updateTestType(
              testTypeModel: const TestTypeModel(
                testTypeId: tTestTypeId,
                testTypeTitle: 'Advanced Vision Test',
                testTypeDescription:
                    'Updated visual acuity and color perception test.',
                testTypeFees: 25.5,
              ),
            ),
          ).called(1);
        },
      );

      testWidgets('Close button pops back to previous route', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.getTestTypeById(testTypeId: tTestTypeId),
        ).thenAnswer((_) async => tTestTypeModel);

        late UpdateTestTypesScreenCubit cubit;
        final router = GoRouter(
          initialLocation: '/home',
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        context.pushNamed(DRoutes.updateTestTypesScreen),
                    child: const Text('OpenUpdate'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: DRoutes.updateTestTypesScreen,
              name: DRoutes.updateTestTypesScreen,
              builder: (context, state) {
                cubit = di.getIt<UpdateTestTypesScreenCubit>();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  cubit.loadTestTypeInfoById(testTypeId: tTestTypeId);
                });
                return BlocProvider.value(
                  value: cubit,
                  child: const UpdateTestTypesScreen(),
                );
              },
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp.router(routerConfig: router, theme: ThemeData.light()),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('OpenUpdate'));
        await tester.pumpAndSettle();

        expect(find.byType(UpdateTestTypesScreen), findsOneWidget);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(find.byType(UpdateTestTypesScreen), findsNothing);
        expect(find.text('OpenUpdate'), findsOneWidget);
      });
    });

    group('Business Rule & Form Validation Flows', () {
      testWidgets(
        'Displays inline validation messages and blocks submission when inputs are invalid',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getTestTypeById(testTypeId: tTestTypeId),
          ).thenAnswer((_) async => tTestTypeModel);

          await pumpDirectScreen(tester);

          await tester.enterText(
            textFieldFor(TestTypeTitleTextFieldWidget),
            '',
          );
          await tester.pumpAndSettle();
          expect(find.text('Test Type Title is required'), findsOneWidget);

          await tester.enterText(
            textFieldFor(TestTypeDescriptionTextFieldWidget),
            '   ',
          );
          await tester.pumpAndSettle();
          expect(
            find.text('Test Type Description is required'),
            findsOneWidget,
          );

          await tester.enterText(
            textFieldFor(TestTypeFeeTextFieldWidget),
            'abc',
          );
          await tester.pumpAndSettle();
          expect(find.text('Please enter a valid fee'), findsOneWidget);

          await tester.enterText(
            textFieldFor(TestTypeFeeTextFieldWidget),
            '-5',
          );
          await tester.pumpAndSettle();
          expect(find.text('Fee can not be negative'), findsOneWidget);

          await tester.enterText(textFieldFor(TestTypeFeeTextFieldWidget), '');
          await tester.pumpAndSettle();
          expect(find.text('Test Type Fee is required'), findsOneWidget);

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Error Saving Test Type'), findsOneWidget);
          expect(
            find.text('Please fill all required fields correctly'),
            findsOneWidget,
          );

          await tester.tap(find.text('Ok'));
          await tester.pumpAndSettle();

          verifyNever(
            () => mockDataSource.updateTestType(
              testTypeModel: any(named: 'testTypeModel'),
            ),
          );
        },
      );

      testWidgets(
        'Shows Invalid Test Type Id error dialog when testTypeId is null',
        (WidgetTester tester) async {
          late UpdateTestTypesScreenCubit cubit;
          final router = GoRouter(
            initialLocation: DRoutes.updateTestTypesScreen,
            routes: [
              GoRoute(
                path: DRoutes.updateTestTypesScreen,
                builder: (context, state) {
                  cubit = di.getIt<UpdateTestTypesScreenCubit>();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    cubit.loadTestTypeInfoById(testTypeId: null);
                  });
                  return BlocProvider.value(
                    value: cubit,
                    child: const UpdateTestTypesScreen(),
                  );
                },
              ),
            ],
          );

          await tester.pumpWidget(
            MaterialApp.router(routerConfig: router, theme: ThemeData.light()),
          );
          await tester.pumpAndSettle();

          expect(find.text('Error Loading Test Types'), findsOneWidget);
          expect(find.text('Invalid Test Type Id'), findsOneWidget);

          await tester.tap(find.text('Ok'));
          await tester.pumpAndSettle();

          verifyNever(
            () => mockDataSource.getTestTypeById(
              testTypeId: any(named: 'testTypeId'),
            ),
          );
        },
      );
    });

    group('Infrastructure / DataSource Failure Flows', () {
      testWidgets(
        'Shows error dialog when DataSource fails to load test type by ID',
        (WidgetTester tester) async {
          when(() => mockDataSource.getTestTypeById(testTypeId: 99)).thenThrow(
            const RecordNotFoundException(
              'Test type with the given ID does not exist.',
            ),
          );

          await pumpDirectScreen(tester, testTypeId: 99);

          expect(find.text('Error Loading Test Types'), findsOneWidget);
          expect(
            find.text('Test type with the given ID does not exist.'),
            findsOneWidget,
          );

          await tester.tap(find.text('Ok'));
          await tester.pumpAndSettle();

          expect(find.text('Error Loading Test Types'), findsNothing);
        },
      );

      testWidgets(
        'Shows error dialog when DataSource throws exception during save',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getTestTypeById(testTypeId: tTestTypeId),
          ).thenAnswer((_) async => tTestTypeModel);
          when(
            () => mockDataSource.updateTestType(
              testTypeModel: any(named: 'testTypeModel'),
            ),
          ).thenThrow(
            const RecordNotFoundException(
              'Test type not found to update data.',
            ),
          );

          await pumpDirectScreen(tester);

          await tester.enterText(
            textFieldFor(TestTypeTitleTextFieldWidget),
            'Vision Test Updated',
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Error Saving Test Type'), findsOneWidget);
          expect(
            find.text('Test type not found to update data.'),
            findsOneWidget,
          );

          await tester.tap(find.text('Ok'));
          await tester.pumpAndSettle();

          expect(find.text('Error Saving Test Type'), findsNothing);
        },
      );
    });
  });
}
