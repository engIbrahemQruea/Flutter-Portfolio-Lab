import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/manage_users/data/datasources/user_local_data_source.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:dvld/features/manage_users/data/repositoriesImp/user_repository_impl.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/delete_user_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_all_users_usecase.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_password_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_person_id_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_name_use_case.dart';
import 'package:dvld/features/manage_users/presentation/helpers/enum_users_filter_option.dart';
import 'package:dvld/features/manage_users/presentation/logic/cubit/manage_users_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/helpers/enum_user_menu_action.dart';
import 'package:dvld/features/manage_users/presentation/screens/manage_users_screen.dart';
import 'package:dvld/features/manage_users/presentation/screens/widgets/is_active_option_drop_down_menu_field_widget.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class MockUserLocalDataSource extends Mock implements UserLocalDataSource {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockUserLocalDataSource mockDataSource;
  late GoRouter testRouter;

  const tUser1 = UserEntity(
    userID: 1,
    personID: 10,
    userName: 'admin',
    password: 'password123',
    isActive: true,
  );

  const tUser2 = UserEntity(
    userID: 2,
    personID: 20,
    userName: 'user2',
    password: 'password456',
    isActive: false,
  );

  final tModel1 = UserModel.fromEntity(tUser1);
  final tModel2 = UserModel.fromEntity(tUser2);

  setUp(() async {
    mockDataSource = MockUserLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<UserLocalDataSource>(mockDataSource);

    di.getIt.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(di.getIt<UserLocalDataSource>()),
    );
    di.getIt.registerLazySingleton<GetAllUsersUseCase>(
      () => GetAllUsersUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<DeleteUserUseCase>(
      () => DeleteUserUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByPasswordUseCase>(
      () => GetUserInfoByPasswordUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByPersonIdUseCase>(
      () => GetUserInfoByPersonIdUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByUserNameUseCase>(
      () => GetUserInfoByUserNameUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByUserIdUseCase>(
      () => GetUserInfoByUserIdUseCase(di.getIt<UserRepository>()),
    );

    di.getIt.registerFactory<ManageUsersCubit>(
      () => ManageUsersCubit(
        di.getIt<GetAllUsersUseCase>(),
        di.getIt<GetUserInfoByPasswordUseCase>(),
        di.getIt<GetUserInfoByPersonIdUseCase>(),
        di.getIt<GetUserInfoByUserNameUseCase>(),
        di.getIt<GetUserInfoByUserIdUseCase>(),
        di.getIt<DeleteUserUseCase>(),
      )..getAllUsers(),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.manageUsersScreen,
      routes: [
        GoRoute(
          path: DRoutes.manageUsersScreen,
          name: DRoutes.manageUsersScreen,
          builder: (context, state) => BlocProvider(
            create: (context) => di.getIt<ManageUsersCubit>(),
            child: const ManageUsersScreen(),
          ),
          routes: [
            GoRoute(
              path: DRoutes.addUpdateUsersScreen,
              name: DRoutes.addUpdateUsersScreen,
              builder: (context, state) {
                final userId = state.uri.queryParameters['userId'];
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          userId == null
                              ? 'AddUpdateUsersScreen:add'
                              : 'AddUpdateUsersScreen:$userId',
                        ),
                        ElevatedButton(
                          onPressed: () => context.pop(true),
                          child: const Text('ReturnSuccess'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            GoRoute(
              path: DRoutes.showDetailsUserScreen,
              name: DRoutes.showDetailsUserScreen,
              builder: (context, state) {
                final userId = state.uri.queryParameters['userId'];
                return Scaffold(
                  body: Center(child: Text('ShowDetailsUserScreen:$userId')),
                );
              },
            ),
            GoRoute(
              path: DRoutes.changePasswordUserScreen,
              name: DRoutes.changePasswordUserScreen,
              builder: (context, state) {
                final userId = state.uri.queryParameters['userId'];
                return Scaffold(
                  body: Center(child: Text('ChangePasswordUserScreen:$userId')),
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

  Future<void> selectFilterOption(WidgetTester tester, String label) async {
    await tester.tap(find.byType(DropdownMenuFormField<EnUsersFilterOption>));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, label).last);
    await tester.pumpAndSettle();
  }

  Future<void> selectIsActiveOption(WidgetTester tester, String label) async {
    await tester.tap(find.byType(IsActiveOptionDropDownMenuFieldWidget));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, label).last);
    await tester.pumpAndSettle();
  }

  Future<void> openContextMenuForUser(
    WidgetTester tester,
    String userName,
  ) async {
    await tester.tap(find.text(userName), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
  }

  group('ManageUsersScreen - Feature Integration Tests', () {
    group('Happy Path - List, Filter, Navigation & Actions', () {
      testWidgets('Fetches and displays users list with total count', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.getAllUsers(),
        ).thenAnswer((_) async => [tModel1, tModel2]);

        await pumpScreen(tester);

        expect(find.byType(ManageUsersScreen), findsOneWidget);
        expect(find.text('Manage Users Screen'), findsOneWidget);
        expect(find.text('admin'), findsOneWidget);
        expect(find.text('user2'), findsOneWidget);
        expect(find.text('Total Users: 2'), findsOneWidget);
        verify(() => mockDataSource.getAllUsers()).called(1);
      });

      testWidgets('Filters users by User Name with debounce', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.getAllUsers(),
        ).thenAnswer((_) async => [tModel1, tModel2]);
        when(
          () => mockDataSource.getUserInfoByUserName(userName: 'admin'),
        ).thenAnswer((_) async => tModel1);

        await pumpScreen(tester);

        await selectFilterOption(tester, 'User Name');
        await tester.enterText(
          find.byKey(const ValueKey('user_search_userName')),
          'admin',
        );
        await tester.pump(const Duration(milliseconds: 550));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(SfDataGrid),
            matching: find.text('admin'),
          ),
          findsOneWidget,
        );
        expect(find.text('user2'), findsNothing);
        expect(find.text('Total Users: 1'), findsOneWidget);
        verify(
          () => mockDataSource.getUserInfoByUserName(userName: 'admin'),
        ).called(1);
      });

      testWidgets('Filters users by Is Active dropdown (Yes / No / All)', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.getAllUsers(),
        ).thenAnswer((_) async => [tModel1, tModel2]);

        await pumpScreen(tester);

        await selectFilterOption(tester, 'Is Active');

        await selectIsActiveOption(tester, 'Yes');

        expect(find.text('admin'), findsOneWidget);
        expect(find.text('user2'), findsNothing);
        expect(find.text('Total Users: 1'), findsOneWidget);

        await selectIsActiveOption(tester, 'No');

        expect(find.text('admin'), findsNothing);
        expect(find.text('user2'), findsOneWidget);
        expect(find.text('Total Users: 1'), findsOneWidget);
      });

      testWidgets(
        'Navigates to AddUpdateUsersScreen via Add button and reloads on return true',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getAllUsers(),
          ).thenAnswer((_) async => [tModel1]);

          await pumpScreen(tester);

          await tester.tap(find.byTooltip('Add User'));
          await tester.pumpAndSettle();

          expect(find.text('AddUpdateUsersScreen:add'), findsOneWidget);

          await tester.tap(find.text('ReturnSuccess'));
          await tester.pumpAndSettle();

          expect(find.byType(ManageUsersScreen), findsOneWidget);
          verify(() => mockDataSource.getAllUsers()).called(2);
        },
      );

      testWidgets(
        'Context menu Show Details, Edit User, and Change Password navigate with userId',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getAllUsers(),
          ).thenAnswer((_) async => [tModel1, tModel2]);

          await pumpScreen(tester);

          await openContextMenuForUser(tester, 'admin');
          expect(find.text(EnUserMenuAction.showDetails.label), findsOneWidget);
          await tester.tap(find.text(EnUserMenuAction.showDetails.label));
          await tester.pumpAndSettle();
          expect(find.text('ShowDetailsUserScreen:1'), findsOneWidget);

          testRouter.pop();
          await tester.pumpAndSettle();

          await openContextMenuForUser(tester, 'admin');
          await tester.tap(find.text(EnUserMenuAction.edit.label));
          await tester.pumpAndSettle();
          expect(find.text('AddUpdateUsersScreen:1'), findsOneWidget);

          testRouter.pop();
          await tester.pumpAndSettle();

          await openContextMenuForUser(tester, 'admin');
          await tester.tap(find.text(EnUserMenuAction.changePassword.label));
          await tester.pumpAndSettle();
          expect(find.text('ChangePasswordUserScreen:1'), findsOneWidget);
        },
      );

      testWidgets(
        'Context menu Delete User confirms, deletes via DataSource, and refreshes list',
        (WidgetTester tester) async {
          var callCount = 0;
          when(() => mockDataSource.getAllUsers()).thenAnswer((_) async {
            callCount++;
            return callCount == 1 ? [tModel1, tModel2] : [tModel2];
          });
          when(
            () => mockDataSource.deleteUser(userID: 1),
          ).thenAnswer((_) async => true);

          await pumpScreen(tester);

          await openContextMenuForUser(tester, 'admin');
          await tester.tap(find.text(EnUserMenuAction.delete.label));
          await tester.pumpAndSettle();

          expect(find.text('Delete User'), findsOneWidget);
          expect(
            find.text('Are you sure you want to delete this user?'),
            findsOneWidget,
          );

          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();

          expect(find.text('Success'), findsOneWidget);
          expect(find.text('Deleted User Successfully'), findsOneWidget);

          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();

          expect(find.text('admin'), findsNothing);
          expect(find.text('user2'), findsOneWidget);
          verify(() => mockDataSource.deleteUser(userID: 1)).called(1);
          verify(() => mockDataSource.getAllUsers()).called(2);
        },
      );
    });

    group('Empty & Validation Flows', () {
      testWidgets('Displays empty state when DataSource returns empty list', (
        WidgetTester tester,
      ) async {
        when(() => mockDataSource.getAllUsers()).thenAnswer((_) async => []);

        await pumpScreen(tester);

        expect(find.byType(ManageUsersScreen), findsOneWidget);
        expect(find.text('No Users Found 😔'), findsOneWidget);
      });

      testWidgets(
        'Displays empty state when search by User Name finds no match',
        (WidgetTester tester) async {
          when(
            () => mockDataSource.getAllUsers(),
          ).thenAnswer((_) async => [tModel1]);
          when(
            () => mockDataSource.getUserInfoByUserName(userName: 'unknown'),
          ).thenAnswer((_) async => null);

          await pumpScreen(tester);

          await selectFilterOption(tester, 'User Name');
          await tester.enterText(
            find.byKey(const ValueKey('user_search_userName')),
            'unknown',
          );
          await tester.pump(const Duration(milliseconds: 550));
          await tester.pumpAndSettle();

          expect(find.text('No Users Found 😔'), findsOneWidget);
        },
      );
    });

    group('Infrastructure / DataSource Failure Flows', () {
      testWidgets(
        'Displays failure message when DataSource throws DatabaseQueryException on getAllUsers',
        (WidgetTester tester) async {
          when(() => mockDataSource.getAllUsers()).thenThrow(
            const DatabaseQueryException('Failed to load Users list.'),
          );

          await pumpScreen(tester);

          expect(find.byType(ManageUsersScreen), findsOneWidget);
          expect(find.text('Failed to load Users list.'), findsOneWidget);
        },
      );

      testWidgets('Shows error dialog when DataSource fails to delete user', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.getAllUsers(),
        ).thenAnswer((_) async => [tModel1]);
        when(
          () => mockDataSource.deleteUser(userID: 1),
        ).thenAnswer((_) async => false);

        await pumpScreen(tester);

        await openContextMenuForUser(tester, 'admin');
        await tester.tap(find.text(EnUserMenuAction.delete.label));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(find.text('Error'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('User not found to delete in database.'),
          ),
          findsOneWidget,
        );
      });
    });
  });
}
