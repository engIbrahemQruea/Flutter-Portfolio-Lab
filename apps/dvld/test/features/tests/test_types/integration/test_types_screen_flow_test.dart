import 'dart:async';

import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/tests/test_types/data/data_sources/test_type_local_data_source.dart';
import 'package:dvld/features/tests/test_types/data/models/test_type_model.dart';
import 'package:dvld/features/tests/test_types/data/repositories_impl/test_types_repository_impl.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/test_types/domain/use_cases/get_all_test_types_use_case.dart';
import 'package:dvld/features/tests/test_types/ui/logic/test_types_screen_cubit/test_types_screen_cubit.dart';
import 'package:dvld/features/tests/test_types/ui/screens/test_types_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class MockTestTypeLocalDataSource extends Mock
    implements TestTypeLocalDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockTestTypeLocalDataSource mockDataSource;
  late GoRouter testRouter;

  const tTestType1 = TestTypeModel(
    testTypeId: 1,
    testTypeTitle: 'Vision Test',
    testTypeDescription: 'This assesses the applicant visual acuity.',
    testTypeFees: 10.0,
  );

  const tTestType2 = TestTypeModel(
    testTypeId: 2,
    testTypeTitle: 'Written (Theory) Test',
    testTypeDescription: 'This assesses knowledge of traffic rules.',
    testTypeFees: 20.0,
  );

  const tTestType3 = TestTypeModel(
    testTypeId: 3,
    testTypeTitle: 'Practical (Street) Test',
    testTypeDescription: 'This assesses practical driving skills.',
    testTypeFees: 30.0,
  );

  const tUpdatedTestType1 = TestTypeModel(
    testTypeId: 1,
    testTypeTitle: 'Updated Vision Test',
    testTypeDescription: 'Updated visual acuity description.',
    testTypeFees: 15.0,
  );

  setUp(() async {
    mockDataSource = MockTestTypeLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<TestTypeLocalDataSource>(mockDataSource);

    di.getIt.registerLazySingleton<TestTypesRepository>(
      () => TestTypesRepositoryImpl(di.getIt<TestTypeLocalDataSource>()),
    );
    di.getIt.registerLazySingleton<GetAllTestTypesUseCase>(
      () => GetAllTestTypesUseCase(di.getIt<TestTypesRepository>()),
    );
    di.getIt.registerFactory<TestTypesScreenCubit>(
      () => TestTypesScreenCubit(di.getIt<GetAllTestTypesUseCase>()),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.testTypesScreen,
      routes: [
        GoRoute(
          path: DRoutes.testTypesScreen,
          name: DRoutes.testTypesScreen,
          builder: (context, state) => BlocProvider(
            create: (context) =>
                di.getIt<TestTypesScreenCubit>()..getAllTestTypes(),
            child: const TestTypesScreen(),
          ),
          routes: [
            GoRoute(
              path: 'updateTestTypes',
              name: DRoutes.updateTestTypesScreen,
              builder: (context, state) {
                final testTypeId = state.uri.queryParameters['testTypeId'];
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('UpdateTestTypesScreen:$testTypeId'),
                        ElevatedButton(
                          onPressed: () => context.pop(true),
                          child: const Text('ReturnSuccess'),
                        ),
                        ElevatedButton(
                          onPressed: () => context.pop(false),
                          child: const Text('ReturnCancel'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: testRouter, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
  }

  group('TestTypesScreen - Feature Integration Tests', () {
    group('Happy Path - List Display & Navigation', () {
      testWidgets(
        'Shows loading indicator then fetches and displays all test types in SfDataGrid',
        (WidgetTester tester) async {
          final completer = Completer<List<TestTypeModel>>();
          when(
            () => mockDataSource.getAllTestTypes(),
          ).thenAnswer((_) => completer.future);

          await tester.pumpWidget(
            MaterialApp.router(
              routerConfig: testRouter,
              theme: ThemeData.light(),
            ),
          );
          await tester.pump();

          expect(find.byType(TestTypesScreen), findsOneWidget);
          expect(find.text('Test Types'), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);

          completer.complete([tTestType1, tTestType2, tTestType3]);
          await tester.pumpAndSettle();

          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(find.byType(SfDataGrid), findsOneWidget);
          expect(find.text('Test Type ID'), findsOneWidget);
          expect(find.text('Title'), findsOneWidget);
          expect(find.text('Description'), findsOneWidget);
          expect(find.text('Fee'), findsOneWidget);

          expect(find.text('Vision Test'), findsOneWidget);
          expect(find.text('Written (Theory) Test'), findsOneWidget);
          expect(find.text('Practical (Street) Test'), findsOneWidget);
          expect(find.text('10.0'), findsOneWidget);
          expect(find.text('20.0'), findsOneWidget);
          expect(find.text('30.0'), findsOneWidget);
          expect(find.text('Total Records: 3'), findsOneWidget);

          verify(() => mockDataSource.getAllTestTypes()).called(1);
        },
      );

      testWidgets(
        'Context menu Edit navigates to UpdateTestTypesScreen with testTypeId and refreshes list when returning true',
        (WidgetTester tester) async {
          var callCount = 0;
          when(() => mockDataSource.getAllTestTypes()).thenAnswer((_) async {
            callCount++;
            return callCount == 1
                ? [tTestType1, tTestType2]
                : [tUpdatedTestType1, tTestType2];
          });

          await pumpScreen(tester);

          expect(find.text('Vision Test'), findsOneWidget);

          await tester.tap(
            find.text('Vision Test'),
            buttons: kSecondaryMouseButton,
          );
          await tester.pumpAndSettle();

          expect(find.text(TestTypesMenuAction.edit.label), findsOneWidget);

          await tester.tap(find.text(TestTypesMenuAction.edit.label));
          await tester.pumpAndSettle();

          expect(find.text('UpdateTestTypesScreen:1'), findsOneWidget);

          await tester.tap(find.text('ReturnSuccess'));
          await tester.pumpAndSettle();

          expect(find.byType(TestTypesScreen), findsOneWidget);
          expect(find.text('Updated Vision Test'), findsOneWidget);
          expect(find.text('15.0'), findsOneWidget);
          verify(() => mockDataSource.getAllTestTypes()).called(2);
        },
      );

      testWidgets(
        'Context menu Edit does not refresh list when UpdateTestTypesScreen returns false',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getAllTestTypes(),
          ).thenAnswer((_) async => [tTestType1, tTestType2]);

          await pumpScreen(tester);

          await tester.tap(
            find.text('Written (Theory) Test'),
            buttons: kSecondaryMouseButton,
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text(TestTypesMenuAction.edit.label));
          await tester.pumpAndSettle();

          expect(find.text('UpdateTestTypesScreen:2'), findsOneWidget);

          await tester.tap(find.text('ReturnCancel'));
          await tester.pumpAndSettle();

          expect(find.byType(TestTypesScreen), findsOneWidget);
          verify(() => mockDataSource.getAllTestTypes()).called(1);
        },
      );
    });

    group('Empty & Edge Case Flows', () {
      testWidgets(
        'Displays empty state message when DataSource returns empty list',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getAllTestTypes(),
          ).thenAnswer((_) async => []);

          await pumpScreen(tester);

          expect(find.byType(TestTypesScreen), findsOneWidget);
          expect(find.byType(SfDataGrid), findsNothing);
          expect(find.text('No Test Types Found 😔'), findsOneWidget);
          verify(() => mockDataSource.getAllTestTypes()).called(1);
        },
      );

      testWidgets(
        'Secondary tap on column header row does not open Edit context menu',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getAllTestTypes(),
          ).thenAnswer((_) async => [tTestType1]);

          await pumpScreen(tester);

          await tester.tap(find.text('Title'), buttons: kSecondaryMouseButton);
          await tester.pumpAndSettle();

          expect(find.text(TestTypesMenuAction.edit.label), findsNothing);
        },
      );
    });

    group('Infrastructure / DataSource Failure Flows', () {
      testWidgets(
        'Displays error message when DataSource throws DatabaseQueryException',
        (WidgetTester tester) async {
          when(() => mockDataSource.getAllTestTypes()).thenThrow(
            const DatabaseQueryException('Failed to load test types.'),
          );

          await pumpScreen(tester);

          expect(find.byType(TestTypesScreen), findsOneWidget);
          expect(find.byType(SfDataGrid), findsNothing);
          expect(find.text('Failed to load test types.'), findsOneWidget);
          verify(() => mockDataSource.getAllTestTypes()).called(1);
        },
      );
    });
  });
}
