import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/manage_users/data/datasources/user_local_data_source.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:dvld/features/manage_users/data/repositoriesImp/user_repository_impl.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:dvld/features/manage_users/presentation/logic/user_information_card_cubit/user_information_card_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/show_details_user_screen/show_details_user_screen.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockUserLocalDataSource extends Mock implements UserLocalDataSource {}

class MockPeopleLocalDataSource extends Mock implements PeopleLocalDataSource {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockUserLocalDataSource mockUserDataSource;
  late MockPeopleLocalDataSource mockPeopleDataSource;

  const tUserId = 1;
  const tPersonId = 10;
  const tCountryId = 1;

  final tUserModel = UserModel(
    userID: tUserId,
    personID: tPersonId,
    userName: 'admin',
    password: 'password123',
    isActive: true,
  );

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
    mockUserDataSource = MockUserLocalDataSource();
    mockPeopleDataSource = MockPeopleLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<UserLocalDataSource>(mockUserDataSource);
    di.getIt.registerSingleton<PeopleLocalDataSource>(mockPeopleDataSource);

    di.getIt.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(di.getIt<UserLocalDataSource>()),
    );
    di.getIt.registerLazySingleton<PeopleRepos>(
      () => PeopleReposImp(di.getIt<PeopleLocalDataSource>()),
    );

    di.getIt.registerLazySingleton<GetUserInfoByUserIdUseCase>(
      () => GetUserInfoByUserIdUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetInfoByIdUseCase>(
      () => GetInfoByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<GetCountryNameByIdUseCase>(
      () => GetCountryNameByIdUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<UserInformationCardCubit>(
      () => UserInformationCardCubit(
        di.getIt<GetUserInfoByUserIdUseCase>(),
        di.getIt<GetInfoByIdUseCase>(),
        di.getIt<GetCountryNameByIdUseCase>(),
      ),
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  GoRouter buildRouter({int? userId}) {
    final location = userId == null
        ? DRoutes.showDetailsUserScreen
        : '${DRoutes.showDetailsUserScreen}?userId=$userId';
    return GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.push(location),
                child: const Text('Open Details'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: DRoutes.showDetailsUserScreen,
          name: DRoutes.showDetailsUserScreen,
          builder: (context, state) {
            final userIdStr = state.uri.queryParameters['userId'];
            final id = userIdStr == null ? null : int.parse(userIdStr);
            return BlocProvider(
              create: (context) =>
                  di.getIt<UserInformationCardCubit>()
                    ..getUserDetails(userId: id),
              child: const ShowDetailsUserScreen(),
            );
          },
        ),
        GoRoute(
          path: DRoutes.addUpdatePeopleScreen,
          name: DRoutes.addUpdatePeopleScreen,
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.pop(true),
                child: const Text('Save Person'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> openDetailsScreen(
    WidgetTester tester, {
    int? userId = tUserId,
  }) async {
    final router = buildRouter(userId: userId);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Details'));
    await tester.pumpAndSettle();
  }

  group('ShowDetailsUserScreen - Feature Integration Tests', () {
    group('Happy Path', () {
      testWidgets('Loads and displays user, person, and country details', (
        WidgetTester tester,
      ) async {
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenAnswer((_) async => tUserModel);
        when(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => tPersonModel);
        when(
          () => mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
        ).thenAnswer((_) async => 'Jordan');

        await openDetailsScreen(tester);

        expect(find.byType(ShowDetailsUserScreen), findsOneWidget);
        expect(find.text('User Details'), findsOneWidget);
        expect(find.text('John M D Doe'), findsOneWidget);
        expect(find.text('Jordan'), findsOneWidget);
        expect(find.text('User ID : 1'), findsOneWidget);
        expect(find.text('User Name : admin'), findsOneWidget);
        expect(find.text('Active'), findsOneWidget);

        verify(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).called(1);
        verify(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).called(1);
        verify(
          () => mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
        ).called(1);
      });

      testWidgets('Close button pops back to previous screen', (
        WidgetTester tester,
      ) async {
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenAnswer((_) async => tUserModel);
        when(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => tPersonModel);
        when(
          () => mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
        ).thenAnswer((_) async => 'Jordan');

        await openDetailsScreen(tester);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(find.byType(ShowDetailsUserScreen), findsNothing);
        expect(find.text('Open Details'), findsOneWidget);
      });
    });

    group('Business Rule & Empty/Null Record Flows', () {
      testWidgets(
        'Sets failure state and shows error dialog when userId is 0',
        (WidgetTester tester) async {
          when(
            () => mockUserDataSource.getUserInfoById(userID: 0),
          ).thenAnswer((_) async => null);

          await openDetailsScreen(tester, userId: 1);
          final cubit = BlocProvider.of<UserInformationCardCubit>(
            tester.element(find.byType(ShowDetailsUserScreen)),
          );
          await cubit.getUserDetails(userId: 0);
          await tester.pumpAndSettle();

          expect(find.text('Error Loading User'), findsAtLeast(1));
          expect(find.text('Invalid user ID'), findsAtLeast(1));
        },
      );

      testWidgets('Shows error dialog when user is not found in database', (
        WidgetTester tester,
      ) async {
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenAnswer((_) async => null);

        await openDetailsScreen(tester);

        expect(find.text('Error Loading User'), findsOneWidget);
        expect(find.text('User not found'), findsOneWidget);
      });

      testWidgets('Shows error dialog when linked person is not found', (
        WidgetTester tester,
      ) async {
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenAnswer((_) async => tUserModel);
        when(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => null);

        await openDetailsScreen(tester);

        expect(find.text('Error Loading User'), findsOneWidget);
        expect(find.text('Person not found'), findsOneWidget);
      });
    });

    group('Infrastructure / DataSource Failure Flow', () {
      testWidgets(
        'Shows error dialog when DataSource throws DatabaseQueryException',
        (WidgetTester tester) async {
          when(
            () => mockUserDataSource.getUserInfoById(userID: tUserId),
          ).thenThrow(
            const DatabaseQueryException('Failed to load User Info.'),
          );

          await openDetailsScreen(tester);

          expect(find.text('Error Loading User'), findsOneWidget);
          expect(find.text('Failed to load User Info.'), findsOneWidget);
        },
      );
    });
  });
}
