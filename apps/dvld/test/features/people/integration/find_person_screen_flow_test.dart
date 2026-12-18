import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_national_no_use_case.dart';
import 'package:dvld/features/people/presentation/find_person_screen/find_person_screen.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/search_button.dart';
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
  const tNationalNo = '123456789';
  const tCountryId = 1;

  final tPersonModel = PeopleModels(
    personId: tPersonId,
    nationalNo: tNationalNo,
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
      () => GetInfoByNationalNoUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => GetCountryNameByIdUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<PersonSelectorCubit>(
      () => PersonSelectorCubit(
        di.getIt<GetInfoByIdUseCase>(),
        di.getIt<GetInfoByNationalNoUseCase>(),
        di.getIt<GetCountryNameByIdUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: '/findPerson',
      routes: [
        GoRoute(
          path: '/findPerson',
          builder: (context, state) => BlocProvider(
            create: (context) => di.getIt<PersonSelectorCubit>(),
            child: const FindPersonScreen(),
          ),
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

  group('FindPersonScreen - Feature Integration Tests', () {
    testWidgets(
      'Happy Path - Searches person by ID and displays card successfully',
      (WidgetTester tester) async {
        when(
          () => mockDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => tPersonModel);
        when(
          () => mockDataSource.getCountryNameById(countryId: tCountryId),
        ).thenAnswer((_) async => 'Jordan');

        await pumpScreen(tester);

        expect(find.byType(FindPersonScreen), findsOneWidget);
        expect(find.text('Find  Person Screen '), findsOneWidget);

        await tester.enterText(
          find.byWidgetPredicate(
            (w) => w is TextField && w.decoration?.labelText == 'Search',
          ),
          '$tPersonId',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(SearchButton, 'Search'));
        await tester.pumpAndSettle();

        expect(find.text('John M D Doe'), findsOneWidget);
        expect(find.text('Jordan'), findsOneWidget);
        verify(() => mockDataSource.getInfoById(personID: tPersonId)).called(1);
      },
    );

    testWidgets(
      'DataSource Failure Flow - Shows error dialog when person not found',
      (WidgetTester tester) async {
        when(
          () => mockDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => null);

        await pumpScreen(tester);

        await tester.enterText(
          find.byWidgetPredicate(
            (w) => w is TextField && w.decoration?.labelText == 'Search',
          ),
          '$tPersonId',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(SearchButton, 'Search'));
        await tester.pumpAndSettle();

        expect(find.text('Search Error'), findsOneWidget);
        expect(find.text('This Person not found in database'), findsOneWidget);
      },
    );
  });
}
