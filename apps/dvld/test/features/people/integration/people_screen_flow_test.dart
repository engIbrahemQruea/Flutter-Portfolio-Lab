import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/delete_people_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_list_people_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_people_by_first_name_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_people_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_people_by_national_no_use_case.dart';
import 'package:dvld/features/people/presentation/logic/cubit/get_all_people_cubit.dart';
import 'package:dvld/features/people/presentation/screens/people_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class MockPeopleLocalDataSource extends Mock implements PeopleLocalDataSource {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockPeopleLocalDataSource mockDataSource;
  late GoRouter testRouter;

  final tPerson1 = PeopleModels(
    personId: 1,
    nationalNo: '123456789',
    firstName: 'John',
    secondName: 'M',
    thirdName: 'D',
    lastName: 'Doe',
    dateOfBirth: '1990-01-01',
    gender: 0,
    address: '123 Main St',
    phone: '555-1234',
    email: 'john@example.com',
    nationalityCountryId: 1,
    imagePath: null,
  );

  final tPerson2 = PeopleModels(
    personId: 2,
    nationalNo: '987654321',
    firstName: 'Jane',
    secondName: 'A',
    thirdName: 'B',
    lastName: 'Smith',
    dateOfBirth: '1992-05-10',
    gender: 1,
    address: '456 Oak Ave',
    phone: '555-5678',
    email: 'jane@example.com',
    nationalityCountryId: 1,
    imagePath: null,
  );

  setUp(() async {
    mockDataSource = MockPeopleLocalDataSource();

    when(
      () => mockDataSource.getListPeople(),
    ).thenAnswer((_) async => [tPerson1, tPerson2]);

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<PeopleLocalDataSource>(mockDataSource);

    di.getIt.registerLazySingleton<PeopleRepos>(
      () => PeopleReposImp(di.getIt<PeopleLocalDataSource>()),
    );
    di.getIt.registerLazySingleton(
      () => GetListPeopleUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => GetPeopleByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => GetPeopleByNationalNoUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => GetPeopleByFirstNameUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => DeletePeopleUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<GetAllPeopleCubit>(
      () => GetAllPeopleCubit(
        di.getIt<GetListPeopleUseCase>(),
        di.getIt<GetPeopleByIdUseCase>(),
        di.getIt<GetPeopleByNationalNoUseCase>(),
        di.getIt<GetPeopleByFirstNameUseCase>(),
        di.getIt<DeletePeopleUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.peopleScreen,
      routes: [
        GoRoute(
          path: DRoutes.peopleScreen,
          name: DRoutes.peopleScreen,
          builder: (context, state) => BlocProvider(
            create: (context) => di.getIt<GetAllPeopleCubit>(),
            child: const PeopleScreen(),
          ),
          routes: [
            GoRoute(
              path: DRoutes.addUpdatePeopleScreen,
              name: DRoutes.addUpdatePeopleScreen,
              builder: (context, state) => const Scaffold(
                body: Center(child: Text('AddUpdatePeopleScreen')),
              ),
            ),
            GoRoute(
              path: DRoutes.personDetailsScreen,
              name: DRoutes.personDetailsScreen,
              builder: (context, state) => const Scaffold(
                body: Center(child: Text('PersonDetailsScreen')),
              ),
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

  group('PeopleScreen - Feature Integration Tests', () {
    testWidgets('Happy Path - Fetches and displays people successfully', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester);

      expect(find.byType(PeopleScreen), findsOneWidget);
      expect(find.text('Manage People'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SfDataGrid),
          matching: find.text('John'),
        ),
        findsOneWidget,
      );
      verify(() => mockDataSource.getListPeople()).called(1);
    });

    testWidgets('Empty State - Displays no people found message', (
      WidgetTester tester,
    ) async {
      when(() => mockDataSource.getListPeople()).thenAnswer((_) async => []);

      await pumpScreen(tester);

      expect(find.byType(PeopleScreen), findsOneWidget);
      expect(
        find.text(' No people found. Please add some people. '),
        findsOneWidget,
      );
    });

    testWidgets(
      'DataSource Failure Flow - Displays error message when fetch fails',
      (WidgetTester tester) async {
        when(() => mockDataSource.getListPeople()).thenThrow(
          const DatabaseQueryException('Failed to load people list.'),
        );

        await pumpScreen(tester);

        expect(find.byType(PeopleScreen), findsOneWidget);
        expect(find.text('Failed to fetch people'), findsOneWidget);
      },
    );
  });
}
