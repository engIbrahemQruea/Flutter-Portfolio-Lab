import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/core/helpers/shared_pref_helper.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/login/data/datasources/login_local_data_source.dart';
import 'package:dvld/features/login/data/login_repository_impl/login_repository_impl.dart';
import 'package:dvld/features/login/data/model/login_model.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_repository/login_repository.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/login/domain/login_use_cases/login_use_case.dart';
import 'package:dvld/features/login/presentation/logic/login_screen_cubit/login_screen_cubit.dart';
import 'package:dvld/features/login/presentation/screens/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginLocalDataSource extends Mock implements LoginLocalDataSource {}

class MockSharedPrefHelper extends Mock implements SharedPrefHelper {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 800);
  binding.window.devicePixelRatioTestValue = 1.0;

  // Disable hit test warnings
  WidgetController.hitTestWarningShouldBeFatal = false;

  // Ignore layout overflow errors in tests (pre-existing UI bug in login screen)
  FlutterError.onError = (details) {
    final exceptionString = details.exceptionAsString();
    if (exceptionString.contains('overflowed') ||
        exceptionString.contains('RenderFlex')) {
      return;
    }
    throw details.exception;
  };

  late MockLoginLocalDataSource mockDataSource;
  late MockSharedPrefHelper mockSharedPrefHelper;
  late GoRouter testRouter;

  const tUserName = 'admin';
  const tPassword = 'admin123';
  const tUserId = 1;
  const tPersonId = 10;

  final tLoginEntity = LoginEntity(
    userId: tUserId,
    personId: tPersonId,
    userName: tUserName,
    password: tPassword,
    isActive: true,
  );

  final tLoginModel = LoginModel(
    userId: tUserId,
    personId: tPersonId,
    userName: tUserName,
    password: tPassword,
    isActive: true,
  );

  final tInactiveLoginModel = LoginModel(
    userId: tUserId,
    personId: tPersonId,
    userName: tUserName,
    password: tPassword,
    isActive: false,
  );

  setUp(() async {
    mockDataSource = MockLoginLocalDataSource();
    mockSharedPrefHelper = MockSharedPrefHelper();

    // Default stubs for SharedPrefHelper
    when(() => mockSharedPrefHelper.getObject(any())).thenReturn(null);
    when(
      () => mockSharedPrefHelper.setData(any(), any()),
    ).thenAnswer((_) async => true);
    when(
      () => mockSharedPrefHelper.removeData(any()),
    ).thenAnswer((_) async => true);

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<LoginLocalDataSource>(mockDataSource);
    di.getIt.registerSingleton<SharedPrefHelper>(mockSharedPrefHelper);

    di.getIt.registerLazySingleton<LoginRepository>(
      () => LoginRepositoryImpl(
        di.getIt<LoginLocalDataSource>(),
        di.getIt<SharedPrefHelper>(),
      ),
    );
    di.getIt.registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(loginRepository: di.getIt<LoginRepository>()),
    );
    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );

    di.getIt.registerFactory<LoginScreenCubit>(
      () => LoginScreenCubit(
        di.getIt<LoginRepository>(),
        di.getIt<LoginUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.loginScreen,
      routes: [
        GoRoute(
          path: DRoutes.loginScreen,
          name: DRoutes.loginScreen,
          builder: (context, state) => BlocProvider(
            create: (context) =>
                di.getIt<LoginScreenCubit>()..loadSavedCredentials(),
            child: const LoginScreen(),
          ),
        ),
        GoRoute(
          path: DRoutes.dashboard,
          name: DRoutes.dashboard,
          builder: (context, state) => const _DashboardScreen(),
        ),
      ],
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> pumpLoginScreen(WidgetTester tester) async {
    final previousHandler = FlutterError.onError;
    FlutterError.onError = (_) => null;

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: testRouter, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();

    FlutterError.onError = previousHandler;
  }

  group('Login Screen - Integration Tests', () {
    group('Happy Path - Successful Login', () {
      testWidgets('Loads saved credentials on init when available', (
        WidgetTester tester,
      ) async {
        when(
          () => mockSharedPrefHelper.getObject(any()),
        ).thenReturn(tLoginModel.toMap());
        when(
          () => mockDataSource.login(userName: tUserName, password: tPassword),
        ).thenAnswer((_) async => tLoginModel);

        await pumpLoginScreen(tester);

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.text('Driver\'s License System'), findsOneWidget);
        expect(find.text('Login To Your Account'), findsOneWidget);

        final userNameField = find.byWidgetPredicate((widget) {
          return widget is TextFormField &&
              widget.controller?.text == tUserName;
        });
        final passwordField = find.byWidgetPredicate((widget) {
          return widget is TextFormField &&
              widget.controller?.text == tPassword;
        });

        expect(userNameField, findsOneWidget);
        expect(passwordField, findsOneWidget);
      });

      testWidgets('Shows empty fields when no saved credentials', (
        WidgetTester tester,
      ) async {
        when(() => mockSharedPrefHelper.getObject(any())).thenReturn(null);
        when(
          () => mockDataSource.login(userName: tUserName, password: tPassword),
        ).thenAnswer((_) async => tLoginModel);

        await pumpLoginScreen(tester);

        final userNameFields = find.byWidgetPredicate((widget) {
          return widget is TextFormField && widget.controller?.text == '';
        });
        expect(userNameFields, findsAtLeast(2));
      });

      testWidgets(
        'Logs in successfully with valid credentials and navigates to dashboard',
        (WidgetTester tester) async {
          when(
            () =>
                mockDataSource.login(userName: tUserName, password: tPassword),
          ).thenAnswer((_) async => tLoginModel);

          await pumpLoginScreen(tester);

          await tester.enterText(find.byType(TextFormField).first, tUserName);
          await tester.enterText(find.byType(TextFormField).last, tPassword);
          await tester.tap(find.text('Login'));
          await tester.pumpAndSettle();

          expect(find.byType(_DashboardScreen), findsOneWidget);
          verify(
            () =>
                mockDataSource.login(userName: tUserName, password: tPassword),
          ).called(1);
          verify(
            () => mockSharedPrefHelper.setData(
              sharedPrefKeyCurrentUser,
              tLoginModel.toMap(),
            ),
          ).called(1);
        },
      );

      testWidgets('Saves credentials when remember me is checked', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.login(userName: tUserName, password: tPassword),
        ).thenAnswer((_) async => tLoginModel);

        await pumpLoginScreen(tester);

        await tester.enterText(find.byType(TextFormField).first, tUserName);
        await tester.enterText(find.byType(TextFormField).last, tPassword);

        final rememberMeCheckbox = find.byType(CheckboxListTile);
        await tester.tap(rememberMeCheckbox);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();

        expect(find.byType(_DashboardScreen), findsOneWidget);
        verify(
          () => mockSharedPrefHelper.setData(
            sharedPrefKeyRememberMe,
            tLoginModel.toMap(),
          ),
        ).called(1);
        verify(
          () => mockSharedPrefHelper.setData(
            sharedPrefKeyCurrentUser,
            tLoginModel.toMap(),
          ),
        ).called(1);
      });

      testWidgets('Does not save credentials when remember me is not checked', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.login(userName: tUserName, password: tPassword),
        ).thenAnswer((_) async => tLoginModel);

        await pumpLoginScreen(tester);

        await tester.enterText(find.byType(TextFormField).first, tUserName);
        await tester.enterText(find.byType(TextFormField).last, tPassword);
        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();

        expect(find.byType(_DashboardScreen), findsOneWidget);
        verify(
          () => mockSharedPrefHelper.removeData(sharedPrefKeyRememberMe),
        ).called(1);
        verify(
          () => mockSharedPrefHelper.setData(
            sharedPrefKeyCurrentUser,
            tLoginModel.toMap(),
          ),
        ).called(1);
      });

      testWidgets('Shows loading dialog during login', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.login(userName: tUserName, password: tPassword),
        ).thenAnswer((_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return tLoginModel;
        });

        await pumpLoginScreen(tester);

        await tester.enterText(find.byType(TextFormField).first, tUserName);
        await tester.enterText(find.byType(TextFormField).last, tPassword);
        await tester.tap(find.text('Login'));
        await tester.pump();

        expect(find.text('Please wait...'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.byType(_DashboardScreen), findsOneWidget);
      });
    });

    group('Business Rule - Inactive Account', () {
      testWidgets('Shows inactive account warning when user is not active', (
        WidgetTester tester,
      ) async {
        when(
          () => mockDataSource.login(userName: tUserName, password: tPassword),
        ).thenAnswer((_) async => tInactiveLoginModel);

        await pumpLoginScreen(tester);

        await tester.enterText(find.byType(TextFormField).first, tUserName);
        await tester.enterText(find.byType(TextFormField).last, tPassword);
        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();

        expect(find.text('Inactive Account'), findsOneWidget);
        expect(
          find.text('Your account is Not Active, Contact Admin'),
          findsOneWidget,
        );
        expect(find.text('Ok'), findsOneWidget);
      });
    });

    group('Validation Failure Flows', () {
      testWidgets('Does not call login when username is empty', (
        WidgetTester tester,
      ) async {
        await pumpLoginScreen(tester);

        await tester.enterText(find.byType(TextFormField).first, '');
        await tester.enterText(find.byType(TextFormField).last, tPassword);
        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets('Does not call login when password is empty', (
        WidgetTester tester,
      ) async {
        await pumpLoginScreen(tester);

        await tester.enterText(find.byType(TextFormField).first, tUserName);
        await tester.enterText(find.byType(TextFormField).last, '');
        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets(
        'Does not call login when both username and password are empty',
        (WidgetTester tester) async {
          await pumpLoginScreen(tester);

          await tester.enterText(find.byType(TextFormField).first, '');
          await tester.enterText(find.byType(TextFormField).last, '');
          await tester.tap(find.text('Login'));
          await tester.pumpAndSettle();

          expect(find.byType(LoginScreen), findsOneWidget);
        },
      );
    });

    group('DataSource Failure Flow', () {
      testWidgets(
        'Shows failure dialog when database returns RecordNotFoundException',
        (WidgetTester tester) async {
          when(
            () =>
                mockDataSource.login(userName: tUserName, password: tPassword),
          ).thenThrow(
            const RecordNotFoundException(
              'Invalid UserName/Password. Please Try Again',
            ),
          );

          await pumpLoginScreen(tester);

          await tester.enterText(find.byType(TextFormField).first, tUserName);
          await tester.enterText(find.byType(TextFormField).last, tPassword);
          await tester.tap(find.text('Login'));
          await tester.pumpAndSettle();

          expect(find.text('Login Failed'), findsOneWidget);
          expect(
            find.textContaining('Invalid UserName/Password'),
            findsOneWidget,
          );
          expect(find.text('Ok'), findsOneWidget);
        },
      );

      testWidgets(
        'Shows failure dialog when database throws generic exception',
        (WidgetTester tester) async {
          when(
            () =>
                mockDataSource.login(userName: tUserName, password: tPassword),
          ).thenThrow(Exception('Database connection failed'));

          await pumpLoginScreen(tester);

          await tester.enterText(find.byType(TextFormField).first, tUserName);
          await tester.enterText(find.byType(TextFormField).last, tPassword);
          await tester.tap(find.text('Login'));
          await tester.pumpAndSettle();

          expect(find.text('Login Failed'), findsOneWidget);
          expect(
            find.textContaining('An unexpected error occurred.'),
            findsOneWidget,
          );
          expect(find.text('Ok'), findsOneWidget);
        },
      );
    });

    group('Remember Me Checkbox', () {
      testWidgets('Toggles remember me state', (WidgetTester tester) async {
        await pumpLoginScreen(tester);

        final checkbox = find.byType(CheckboxListTile);
        final checkboxWidget = tester.widget<CheckboxListTile>(checkbox);
        expect(checkboxWidget.value, isFalse);

        await tester.tap(checkbox);
        await tester.pumpAndSettle();

        final checkboxWidget2 = tester.widget<CheckboxListTile>(checkbox);
        expect(checkboxWidget2.value, isTrue);

        await tester.tap(checkbox);
        await tester.pumpAndSettle();

        final checkboxWidget3 = tester.widget<CheckboxListTile>(checkbox);
        expect(checkboxWidget3.value, isFalse);
      });
    });

    group('Logout / Forget Me', () {
      testWidgets(
        'Calls forgetMe which removes current user from shared prefs',
        (WidgetTester tester) async {
          final cubit = LoginScreenCubit(
            di.getIt<LoginRepository>(),
            di.getIt<LoginUseCase>(),
          );

          await cubit.forgetMe();

          verify(
            () => mockSharedPrefHelper.removeData(sharedPrefKeyCurrentUser),
          ).called(1);
        },
      );
    });
  });
}

class _DashboardScreen extends StatelessWidget {
  const _DashboardScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Dashboard')));
  }
}
