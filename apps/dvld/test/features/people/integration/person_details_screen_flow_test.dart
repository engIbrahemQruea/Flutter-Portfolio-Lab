import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:dvld/features/people/presentation/person_details_screen/logic/person_details_cubit/person_details_cubit.dart';
import 'package:dvld/features/people/presentation/person_details_screen/person_details_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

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

  const tPersonId = 1;
  const tCountryId = 1;

  final tPersonModel = PeopleModels(
    personId: tPersonId,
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
    nationalityCountryId: tCountryId,
    imagePath: null,
  );

  setUp(() async {
    mockDataSource = MockPeopleLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<PeopleLocalDataSource>(mockDataSource);

    di.getIt.registerLazySingleton<PeopleRepos>(
      () => PeopleReposImp(di.getIt<PeopleLocalDataSource>()),
    );
    di.getIt.registerLazySingleton(
      () => GetInfoByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => GetCountryNameByIdUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<PersonDetailsCubit>(
      () => PersonDetailsCubit(
        di.getIt<GetInfoByIdUseCase>(),
        di.getIt<PeopleRepos>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: '${DRoutes.personDetailsScreen}?personId=$tPersonId',
      routes: [
        GoRoute(
          path: DRoutes.personDetailsScreen,
          name: DRoutes.personDetailsScreen,
          builder: (context, state) {
            final idStr = state.uri.queryParameters['personId'];
            final id = int.parse(idStr!);
            return BlocProvider(
              create: (context) =>
                  di.getIt<PersonDetailsCubit>()
                    ..getInfoPersonDetailsById(personID: id),
              child: PersonDetailsScreen(personId: id),
            );
          },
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

  group('PersonDetailsScreen - Feature Integration Tests', () {
    testWidgets('Happy Path - Loads and displays person details successfully', (
      WidgetTester tester,
    ) async {
      when(
        () => mockDataSource.getInfoById(personID: tPersonId),
      ).thenAnswer((_) async => tPersonModel);
      when(
        () => mockDataSource.getCountryNameById(countryId: tCountryId),
      ).thenAnswer((_) async => 'Jordan');

      await pumpScreen(tester);

      expect(find.byType(PersonDetailsScreen), findsOneWidget);
      expect(find.text('Person Details'), findsOneWidget);
      expect(find.text('John M D Doe'), findsOneWidget);
      expect(find.text('Jordan'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      verify(() => mockDataSource.getInfoById(personID: tPersonId)).called(1);
      verify(
        () => mockDataSource.getCountryNameById(countryId: tCountryId),
      ).called(1);
    });

    testWidgets(
      'DataSource Failure Flow - Displays error message when fetch fails',
      (WidgetTester tester) async {
        when(() => mockDataSource.getInfoById(personID: tPersonId)).thenThrow(
          const DatabaseQueryException('Failed to fetch person details.'),
        );

        await pumpScreen(tester);

        expect(find.byType(PersonDetailsScreen), findsOneWidget);
        expect(find.text('Failed to fetch person details.'), findsOneWidget);
      },
    );
  });
}
