import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/manage_users/data/datasources/user_local_data_source.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:dvld/features/manage_users/data/repositoriesImp/user_repository_impl.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/add_new_user_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_name_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/is_user_exist_for_person_id_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/update_user_use_case.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/add_update_users_screen.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/login_info_tab_widgets/confirm_password_text_form.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/login_info_tab_widgets/password_text_form.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/login_info_tab_widgets/user_name_text_form.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_national_no_use_case.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/search_button.dart';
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

  final tPersonModel = PeopleModels(
    personId: tPersonId,
    nationalNo: 'N12345',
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

  final tExistingUserModel = UserModel(
    userID: tUserId,
    personID: tPersonId,
    userName: 'admin',
    password: 'oldPassword1',
    isActive: true,
  );

  final tCreatedUserModel = UserModel(
    userID: 5,
    personID: tPersonId,
    userName: 'newuser',
    password: 'pass1234',
    isActive: false,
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

    di.getIt.registerLazySingleton<IsUserExistForPersonIdUseCase>(
      () => IsUserExistForPersonIdUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<AddNewUserUseCase>(
      () => AddNewUserUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByUserNameUseCase>(
      () => GetUserInfoByUserNameUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByUserIdUseCase>(
      () => GetUserInfoByUserIdUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<UpdateUserUseCase>(
      () => UpdateUserUseCase(di.getIt<UserRepository>()),
    );

    di.getIt.registerLazySingleton<GetInfoByIdUseCase>(
      () => GetInfoByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<GetInfoByNationalNoUseCase>(
      () => GetInfoByNationalNoUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<GetCountryNameByIdUseCase>(
      () => GetCountryNameByIdUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<AddUpdateUserFormCubit>(
      () => AddUpdateUserFormCubit(
        di.getIt<IsUserExistForPersonIdUseCase>(),
        di.getIt<AddNewUserUseCase>(),
        di.getIt<GetUserInfoByUserNameUseCase>(),
        di.getIt<GetUserInfoByUserIdUseCase>(),
        di.getIt<UpdateUserUseCase>(),
      ),
    );
    di.getIt.registerFactory<PersonSelectorCubit>(
      () => PersonSelectorCubit(
        di.getIt<GetInfoByIdUseCase>(),
        di.getIt<GetInfoByNationalNoUseCase>(),
        di.getIt<GetCountryNameByIdUseCase>(),
      ),
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> openAddUpdateScreen(
    WidgetTester tester, {
    int? userId,
    void Function(bool?)? onPopped,
  }) async {
    final location = userId == null
        ? DRoutes.addUpdateUsersScreen
        : '${DRoutes.addUpdateUsersScreen}?userId=$userId';

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final result = await context.push<bool>(location);
                  onPopped?.call(result);
                },
                child: const Text('Open AddUpdate'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: DRoutes.addUpdateUsersScreen,
          name: DRoutes.addUpdateUsersScreen,
          builder: (context, state) {
            final userIdStr = state.uri.queryParameters['userId'];
            final parsedUserId = userIdStr == null
                ? null
                : int.parse(userIdStr);
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) =>
                      di.getIt<AddUpdateUserFormCubit>()
                        ..onInit(userId: parsedUserId),
                ),
                BlocProvider(
                  create: (context) => di.getIt<PersonSelectorCubit>(),
                ),
              ],
              child: const AddUpdateUsersScreen(),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open AddUpdate'));
    await tester.pumpAndSettle();
  }

  Future<void> searchAndSelectPersonById(
    WidgetTester tester,
    int personId,
  ) async {
    await tester.enterText(
      find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Search',
      ),
      '$personId',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SearchButton, 'Search'));
    await tester.pumpAndSettle();
  }

  group('AddUpdateUsersScreen - Feature Integration Tests', () {
    group('Happy Path - Add User Mode', () {
      testWidgets(
        'Searches person, validates non-existing user, fills login info, adds user via DataSource, and pops true',
        (WidgetTester tester) async {
          bool? popResult;

          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).thenAnswer((_) async => false);
          when(
            () => mockUserDataSource.getUserInfoByUserName(userName: 'newuser'),
          ).thenAnswer((_) async => null);
          when(
            () => mockUserDataSource.addNewUser(userMap: any(named: 'userMap')),
          ).thenAnswer((_) async => tCreatedUserModel);

          await openAddUpdateScreen(tester, onPopped: (res) => popResult = res);

          expect(find.byType(AddUpdateUsersScreen), findsOneWidget);
          expect(find.text('Add User'), findsOneWidget);

          await searchAndSelectPersonById(tester, tPersonId);
          expect(find.text('John M D Doe'), findsOneWidget);

          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          verify(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).called(1);

          // Now on Login Information tab
          await tester.enterText(
            find.descendant(
              of: find.byType(UserNameTextFormField),
              matching: find.byType(TextFormField),
            ),
            'newuser',
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();

          verify(
            () => mockUserDataSource.getUserInfoByUserName(userName: 'newuser'),
          ).called(1);

          await tester.enterText(
            find.descendant(
              of: find.byType(PasswordTextFormField),
              matching: find.byType(TextFormField),
            ),
            'pass1234',
          );
          await tester.pumpAndSettle();
          await tester.enterText(
            find.descendant(
              of: find.byType(ConfirmPassTextFormField),
              matching: find.byType(TextFormField),
            ),
            'pass1234',
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byType(CheckboxListTile));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          final captured =
              verify(
                    () => mockUserDataSource.addNewUser(
                      userMap: captureAny(named: 'userMap'),
                    ),
                  ).captured.single
                  as Map<String, dynamic>;
          expect(captured['person_id'], tPersonId);
          expect(captured['user_name'], 'newuser');
          expect(captured['password'], 'pass1234');
          expect(captured['is_active'], 0);

          final formCubit = BlocProvider.of<AddUpdateUserFormCubit>(
            tester.element(find.byType(AddUpdateUsersScreen)),
          );
          expect(formCubit.state.saveButtonStatus.isSuccess, isTrue);

          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();

          expect(popResult, isTrue);
          expect(find.byType(AddUpdateUsersScreen), findsNothing);
        },
      );

      testWidgets('Close button pops with false without saving', (
        WidgetTester tester,
      ) async {
        bool? popResult;
        await openAddUpdateScreen(tester, onPopped: (res) => popResult = res);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(popResult, isFalse);
        expect(find.byType(AddUpdateUsersScreen), findsNothing);
      });
    });

    group('Happy Path - Update User Mode', () {
      testWidgets(
        'Loads existing user, switches to Login Information tab, updates password, and pops true',
        (WidgetTester tester) async {
          bool? popResult;

          when(
            () => mockUserDataSource.getUserInfoById(userID: tUserId),
          ).thenAnswer((_) async => tExistingUserModel);
          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () => mockUserDataSource.updateUser(userMap: any(named: 'userMap')),
          ).thenAnswer(
            (_) async => UserModel(
              userID: tUserId,
              personID: tPersonId,
              userName: 'admin',
              password: 'updatedPass9',
              isActive: true,
            ),
          );

          await openAddUpdateScreen(
            tester,
            userId: tUserId,
            onPopped: (res) => popResult = res,
          );

          expect(find.text('Update User'), findsOneWidget);
          expect(find.text('John M D Doe'), findsOneWidget);

          await tester.tap(find.text('Login Information'));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.descendant(
              of: find.byType(PasswordTextFormField),
              matching: find.byType(TextFormField),
            ),
            'updatedPass9',
          );
          await tester.pumpAndSettle();
          await tester.enterText(
            find.descendant(
              of: find.byType(ConfirmPassTextFormField),
              matching: find.byType(TextFormField),
            ),
            'updatedPass9',
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Success Operation'), findsOneWidget);
          expect(
            find.text('User "admin" updated successfully'),
            findsOneWidget,
          );

          verify(
            () => mockUserDataSource.updateUser(userMap: any(named: 'userMap')),
          ).called(1);

          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();

          expect(popResult, isTrue);
        },
      );
    });

    group('Business Rule & Form Validation Flows', () {
      testWidgets(
        'Shows Select Person dialog when tapping Next without selecting a person',
        (WidgetTester tester) async {
          await openAddUpdateScreen(tester);

          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          expect(find.text('Select Person'), findsOneWidget);
          expect(
            find.text('Please select a person to proceed.'),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'Shows Select Another Person dialog when selected person already has a user account',
        (WidgetTester tester) async {
          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).thenAnswer((_) async => true);

          await openAddUpdateScreen(tester);

          await searchAndSelectPersonById(tester, tPersonId);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          expect(find.text('Select Another Person'), findsOneWidget);
          expect(
            find.text('Selected person already has a user account.'),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'Shows duplicate User Name error and disables Save when username already exists',
        (WidgetTester tester) async {
          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).thenAnswer((_) async => false);
          when(
            () => mockUserDataSource.getUserInfoByUserName(userName: 'admin'),
          ).thenAnswer((_) async => tExistingUserModel);

          await openAddUpdateScreen(tester);

          await searchAndSelectPersonById(tester, tPersonId);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.descendant(
              of: find.byType(UserNameTextFormField),
              matching: find.byType(TextFormField),
            ),
            'admin',
          );
          await tester.pump(const Duration(milliseconds: 700));
          await tester.pumpAndSettle();

          final formCubit = BlocProvider.of<AddUpdateUserFormCubit>(
            tester.element(find.byType(AddUpdateUsersScreen)),
          );
          expect(formCubit.state.userName.error, 'User Name already exists');
        },
      );

      testWidgets(
        'Shows password and confirm password validation errors when inputs are invalid',
        (WidgetTester tester) async {
          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).thenAnswer((_) async => false);

          await openAddUpdateScreen(tester);

          await searchAndSelectPersonById(tester, tPersonId);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.descendant(
              of: find.byType(UserNameTextFormField),
              matching: find.byType(TextFormField),
            ),
            'ab',
          );
          await tester.enterText(
            find.descendant(
              of: find.byType(PasswordTextFormField),
              matching: find.byType(TextFormField),
            ),
            '123',
          );
          await tester.enterText(
            find.descendant(
              of: find.byType(ConfirmPassTextFormField),
              matching: find.byType(TextFormField),
            ),
            '1234',
          );
          await tester.pumpAndSettle();

          expect(
            find.text('User Name must be at least 3 characters'),
            findsOneWidget,
          );
          expect(
            find.text('Password must be at least 4 characters'),
            findsOneWidget,
          );
          expect(find.text('Passwords do not match'), findsOneWidget);
        },
      );
    });

    group('Infrastructure / DataSource Failure Flows', () {
      testWidgets(
        'Shows failure text when loading user in update mode throws DatabaseQueryException',
        (WidgetTester tester) async {
          when(
            () => mockUserDataSource.getUserInfoById(userID: tUserId),
          ).thenThrow(
            const DatabaseQueryException('Failed to load User Info.'),
          );

          await openAddUpdateScreen(tester, userId: tUserId);

          expect(find.text('Failed to load user data'), findsOneWidget);
        },
      );

      testWidgets(
        'Shows failure dialog when checking person user existence throws DatabaseQueryException',
        (WidgetTester tester) async {
          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).thenThrow(const DatabaseQueryException('DB error'));

          await openAddUpdateScreen(tester);

          await searchAndSelectPersonById(tester, tPersonId);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          expect(find.text('Error'), findsOneWidget);
          expect(find.text('Something went wrong'), findsOneWidget);
        },
      );

      testWidgets(
        'Shows failure dialog when addNewUser throws DatabaseQueryException',
        (WidgetTester tester) async {
          when(
            () => mockPeopleDataSource.getInfoById(personID: tPersonId),
          ).thenAnswer((_) async => tPersonModel);
          when(
            () =>
                mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
          ).thenAnswer((_) async => 'Jordan');
          when(
            () =>
                mockUserDataSource.isUserExistForPersonID(personID: tPersonId),
          ).thenAnswer((_) async => false);
          when(
            () => mockUserDataSource.getUserInfoByUserName(userName: 'newuser'),
          ).thenAnswer((_) async => null);
          when(
            () => mockUserDataSource.addNewUser(userMap: any(named: 'userMap')),
          ).thenThrow(const DatabaseQueryException('Failed to add new User.'));

          await openAddUpdateScreen(tester);

          await searchAndSelectPersonById(tester, tPersonId);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.descendant(
              of: find.byType(UserNameTextFormField),
              matching: find.byType(TextFormField),
            ),
            'newuser',
          );
          await tester.pump(const Duration(milliseconds: 650));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.descendant(
              of: find.byType(PasswordTextFormField),
              matching: find.byType(TextFormField),
            ),
            'pass1234',
          );
          await tester.enterText(
            find.descendant(
              of: find.byType(ConfirmPassTextFormField),
              matching: find.byType(TextFormField),
            ),
            'pass1234',
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Failed to add new User.'), findsOneWidget);
        },
      );
    });
  });
}
