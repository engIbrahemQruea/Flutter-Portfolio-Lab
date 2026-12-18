import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/manage_users/data/datasources/user_local_data_source.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:dvld/features/manage_users/data/repositoriesImp/user_repository_impl.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/change_user_password_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:dvld/features/manage_users/presentation/logic/change_password_user_screen_cubit/cubit/change_password_user_cubit.dart';
import 'package:dvld/features/manage_users/presentation/logic/user_information_card_cubit/user_information_card_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/change_password_user_screen/change_password_user_screen.dart';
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
    password: 'oldPassword1',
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

  setUpAll(() {
    registerFallbackValue(tUserModel);
  });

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
    di.getIt.registerLazySingleton<ChangeUserPasswordUseCase>(
      () => ChangeUserPasswordUseCase(di.getIt<UserRepository>()),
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
    di.getIt.registerFactory<ChangePasswordUserCubit>(
      () => ChangePasswordUserCubit(di.getIt<ChangeUserPasswordUseCase>()),
    );

    when(
      () => mockUserDataSource.getUserInfoById(userID: tUserId),
    ).thenAnswer((_) async => tUserModel);
    when(
      () => mockPeopleDataSource.getInfoById(personID: tPersonId),
    ).thenAnswer((_) async => tPersonModel);
    when(
      () => mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
    ).thenAnswer((_) async => 'Jordan');
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<bool?> openChangePasswordScreen(WidgetTester tester) async {
    bool? poppedResult;
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  poppedResult = await context.push<bool>(
                    '${DRoutes.changePasswordUserScreen}?userId=$tUserId',
                  );
                },
                child: const Text('Open Change Password'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: DRoutes.changePasswordUserScreen,
          name: DRoutes.changePasswordUserScreen,
          builder: (context, state) {
            final userIdStr = state.uri.queryParameters['userId'];
            final userId = userIdStr == null ? null : int.parse(userIdStr);
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) =>
                      di.getIt<UserInformationCardCubit>()
                        ..getUserDetails(userId: userId),
                ),
                BlocProvider(
                  create: (context) => di.getIt<ChangePasswordUserCubit>(),
                ),
              ],
              child: const ChangePasswordUserScreen(),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Change Password'));
    await tester.pumpAndSettle();
    return poppedResult;
  }

  Finder fieldByLabel(String label) => find.byWidgetPredicate(
    (widget) =>
        widget is TextFormField &&
        widget.key == null &&
        true, // matched via AppTextField below
  );

  Future<void> enterIntoAppTextField(
    WidgetTester tester,
    String label,
    String value,
  ) async {
    final fields = find.byType(TextFormField);
    final index = switch (label) {
      'Current Password' => 0,
      'New Password' => 1,
      'Confirm Password' => 2,
      _ => throw ArgumentError('Unknown field $label'),
    };
    await tester.enterText(fields.at(index), value);
    await tester.pumpAndSettle();
  }

  group('ChangePasswordUserScreen - Feature Integration Tests', () {
    group('Happy Path', () {
      testWidgets(
        'Loads user info, validates passwords, updates password via DataSource, and pops on OK',
        (WidgetTester tester) async {
          when(
            () => mockUserDataSource.changeUserPassword(
              userModel: any(named: 'userModel'),
            ),
          ).thenAnswer((_) async => true);

          await openChangePasswordScreen(tester);

          expect(find.byType(ChangePasswordUserScreen), findsOneWidget);
          expect(find.text('Change Password'), findsOneWidget);
          expect(find.text('User Name : admin'), findsOneWidget);

          await enterIntoAppTextField(
            tester,
            'Current Password',
            'oldPassword1',
          );
          await enterIntoAppTextField(tester, 'New Password', 'newPass123');
          await enterIntoAppTextField(tester, 'Confirm Password', 'newPass123');

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Success'), findsOneWidget);
          expect(
            find.text('User password updated successfully'),
            findsOneWidget,
          );

          final captured =
              verify(
                    () => mockUserDataSource.changeUserPassword(
                      userModel: captureAny(named: 'userModel'),
                    ),
                  ).captured.single
                  as UserModel;
          expect(captured.userID, tUserId);
          expect(captured.password, 'newPass123');

          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();

          expect(find.byType(ChangePasswordUserScreen), findsNothing);
          expect(find.text('Open Change Password'), findsOneWidget);
        },
      );

      testWidgets('Close button pops without saving', (
        WidgetTester tester,
      ) async {
        await openChangePasswordScreen(tester);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(find.byType(ChangePasswordUserScreen), findsNothing);
        verifyNever(
          () => mockUserDataSource.changeUserPassword(
            userModel: any(named: 'userModel'),
          ),
        );
      });
    });

    group('Form Validation & Business Rule Flows', () {
      testWidgets('Shows error dialog when submitting empty form', (
        WidgetTester tester,
      ) async {
        await openChangePasswordScreen(tester);

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Error Saving Password'), findsOneWidget);
        expect(
          find.text('Please fill all required fields correctly'),
          findsOneWidget,
        );
        verifyNever(
          () => mockUserDataSource.changeUserPassword(
            userModel: any(named: 'userModel'),
          ),
        );
      });

      testWidgets(
        'Shows field validation errors for wrong current password, short new password, and mismatch confirm password',
        (WidgetTester tester) async {
          await openChangePasswordScreen(tester);

          await enterIntoAppTextField(tester, 'Current Password', 'wrongPass');
          await enterIntoAppTextField(tester, 'New Password', '123');
          await enterIntoAppTextField(tester, 'Confirm Password', '1234');

          expect(find.text('Current Password is not correct'), findsOneWidget);
          expect(
            find.text('Password must be at least 4 characters'),
            findsOneWidget,
          );
          expect(find.text('Passwords do not match'), findsOneWidget);

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Error Saving Password'), findsOneWidget);
          verifyNever(
            () => mockUserDataSource.changeUserPassword(
              userModel: any(named: 'userModel'),
            ),
          );
        },
      );

      testWidgets(
        'Shows not found error when DataSource returns false on changeUserPassword',
        (WidgetTester tester) async {
          when(
            () => mockUserDataSource.changeUserPassword(
              userModel: any(named: 'userModel'),
            ),
          ).thenAnswer((_) async => false);

          await openChangePasswordScreen(tester);

          await enterIntoAppTextField(
            tester,
            'Current Password',
            'oldPassword1',
          );
          await enterIntoAppTextField(tester, 'New Password', 'newPass123');
          await enterIntoAppTextField(tester, 'Confirm Password', 'newPass123');

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Error Saving Password'), findsOneWidget);
          expect(
            find.text('User not found to change password.'),
            findsOneWidget,
          );
        },
      );
    });

    group('Infrastructure / DataSource Failure Flow', () {
      testWidgets(
        'Shows error dialog when DataSource throws DatabaseQueryException',
        (WidgetTester tester) async {
          when(
            () => mockUserDataSource.changeUserPassword(
              userModel: any(named: 'userModel'),
            ),
          ).thenThrow(
            const DatabaseQueryException('Failed to change User password.'),
          );

          await openChangePasswordScreen(tester);

          await enterIntoAppTextField(
            tester,
            'Current Password',
            'oldPassword1',
          );
          await enterIntoAppTextField(tester, 'New Password', 'newPass123');
          await enterIntoAppTextField(tester, 'Confirm Password', 'newPass123');

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();

          expect(find.text('Error Saving Password'), findsOneWidget);
          expect(find.text('Failed to change User password.'), findsOneWidget);
        },
      );
    });
  });
}
