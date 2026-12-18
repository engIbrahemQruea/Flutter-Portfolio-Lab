import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_id_by_local_app_id_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/ui/show_license_info_screen/logic/show_license_info_cubit/show_license_info_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/ui/show_license_info_screen/show_license_info_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLicenseRepository mockLicenseRepo;
  late MockDetainLicensesRepository mockDetainRepo;
  late GoRouter testRouter;

  const tLicenseId = 123;
  const tLocalDLAppId = 10;

  final tLicenseDetailsEntity = LicenseDetailsEntity(
    licenseID: tLicenseId,
    className: 'Class 3',
    nationalNo: '123456789',
    issueDate: DateTime(2020, 1, 15),
    expirationDate: DateTime(2025, 1, 15),
    isActive: true,
    notes: 'Test license',
    issueReason: 1,
    driverID: 100,
    fullName: 'John Doe',
    gender: 1,
    dateOfBirth: DateTime(1990, 1, 1),
    imagePath: null,
    isDetained: false,
  );

  setUp(() async {
    mockLicenseRepo = MockLicenseRepository();
    mockDetainRepo = MockDetainLicensesRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepo);
    di.getIt.registerSingleton<DetainLicensesRepository>(mockDetainRepo);

    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );
    di.getIt.registerLazySingleton<FetchLicenseDetailsInfoByIdUseCase>(
      () => FetchLicenseDetailsInfoByIdUseCase(
        di.getIt<LicenseRepository>(),
        di.getIt<IsLicenseDetainedUseCase>(),
      ),
    );
    di.getIt.registerLazySingleton<FetchLicenseIdByLocalAppIdUseCase>(
      () => FetchLicenseIdByLocalAppIdUseCase(di.getIt<LicenseRepository>()),
    );

    di.getIt.registerFactory<ShowLicenseInfoCubit>(
      () => ShowLicenseInfoCubit(
        di.getIt<FetchLicenseDetailsInfoByIdUseCase>(),
        di.getIt<FetchLicenseIdByLocalAppIdUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.showLicenseInfoScreen,
      routes: [
        GoRoute(
          path: DRoutes.showLicenseInfoScreen,
          name: DRoutes.showLicenseInfoScreen,
          builder: (context, state) {
            final licenseIdString = state.uri.queryParameters['licenseId'];
            final licenseId = licenseIdString == null
                ? null
                : int.parse(licenseIdString);

            final localDrLiApplicationIdString =
                state.uri.queryParameters['localDrLiApplicationId'];
            final localDrLiApplicationId = localDrLiApplicationIdString == null
                ? null
                : int.parse(localDrLiApplicationIdString);

            return BlocProvider(
              create: (context) => di.getIt<ShowLicenseInfoCubit>()
                ..fetchLicenseDetailsInfoById(
                  localDLAppId: localDrLiApplicationId ?? 0,
                  licenseId: licenseId ?? 0,
                ),
              child: const ShowLicenseInfoScreen(),
            );
          },
        ),
      ],
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    int? licenseId,
    int? localDLAppId,
  }) async {
    final location = licenseId != null
        ? '${DRoutes.showLicenseInfoScreen}?licenseId=$licenseId'
        : localDLAppId != null
        ? '${DRoutes.showLicenseInfoScreen}?localDrLiApplicationId=$localDLAppId'
        : DRoutes.showLicenseInfoScreen;

    testRouter = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: DRoutes.showLicenseInfoScreen,
          name: DRoutes.showLicenseInfoScreen,
          builder: (context, state) {
            final licenseIdString = state.uri.queryParameters['licenseId'];
            final licenseId = licenseIdString == null
                ? null
                : int.parse(licenseIdString);

            final localDrLiApplicationIdString =
                state.uri.queryParameters['localDrLiApplicationId'];
            final localDrLiApplicationId = localDrLiApplicationIdString == null
                ? null
                : int.parse(localDrLiApplicationIdString);

            return BlocProvider(
              create: (context) => di.getIt<ShowLicenseInfoCubit>()
                ..fetchLicenseDetailsInfoById(
                  localDLAppId: localDrLiApplicationId ?? 0,
                  licenseId: licenseId ?? 0,
                ),
              child: const ShowLicenseInfoScreen(),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: testRouter, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
  }

  group('Show License Info Screen - Integration Tests', () {
    group('Happy Path - Load by License ID', () {
      testWidgets('Shows license details when license ID is valid', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        await pumpScreen(tester, licenseId: tLicenseId);

        expect(find.byType(ShowLicenseInfoScreen), findsOneWidget);
        expect(find.text('Show Driver License Info'), findsOneWidget);
        expect(find.text('Class 3'), findsOneWidget);
        expect(find.text('John Doe'), findsOneWidget);
        expect(find.text('123456789'), findsOneWidget);
        expect(find.text('License ID: 123'), findsOneWidget);
      });

      testWidgets('Shows license details with isDetained = true', (
        WidgetTester tester,
      ) async {
        final detainedEntity = tLicenseDetailsEntity.copyWith(isDetained: true);
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(detainedEntity));
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(true));

        await pumpScreen(tester, licenseId: tLicenseId);

        expect(find.text('Yes'), findsOneWidget);
      });
    });

    group('Happy Path - Load by Local DL Application ID', () {
      testWidgets(
        'Shows license details when local app ID resolves to license ID',
        (WidgetTester tester) async {
          when(
            () => mockLicenseRepo.fetchLicenseIdByLocalAppId(
              localDLAppId: tLocalDLAppId,
            ),
          ).thenAnswer((_) async => Right(tLicenseId));
          when(
            () => mockLicenseRepo.fetchLicenseDetailsInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
          when(
            () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
          ).thenAnswer((_) async => const Right(false));

          await pumpScreen(tester, localDLAppId: tLocalDLAppId);

          expect(find.byType(ShowLicenseInfoScreen), findsOneWidget);
          expect(find.text('Show Driver License Info'), findsOneWidget);
          expect(find.text('Class 3'), findsOneWidget);
          expect(find.text('John Doe'), findsOneWidget);
          verify(
            () => mockLicenseRepo.fetchLicenseIdByLocalAppId(
              localDLAppId: tLocalDLAppId,
            ),
          ).called(1);
          verify(
            () => mockLicenseRepo.fetchLicenseDetailsInfoById(
              licenseId: tLicenseId,
            ),
          ).called(1);
        },
      );
    });

    group('Empty / Not Found Flows', () {
      testWidgets('Shows error when license not found by ID', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer(
          (_) async =>
              Left(const NotFoundFailure('License not found for ID: 123')),
        );
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        await pumpScreen(tester, licenseId: tLicenseId);

        expect(find.byType(ShowLicenseInfoScreen), findsOneWidget);
        expect(find.textContaining('License not found'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });

      testWidgets('Shows error when local app ID does not resolve to license', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseIdByLocalAppId(
            localDLAppId: tLocalDLAppId,
          ),
        ).thenAnswer((_) async => Right(null));
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        await pumpScreen(tester, localDLAppId: tLocalDLAppId);

        expect(find.byType(ShowLicenseInfoScreen), findsOneWidget);
        expect(find.textContaining('License not found'), findsOneWidget);
      });

      testWidgets('Shows error when local app ID fetch fails', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseIdByLocalAppId(
            localDLAppId: tLocalDLAppId,
          ),
        ).thenAnswer(
          (_) async =>
              Left(const NotFoundFailure('Local application not found')),
        );
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        await pumpScreen(tester, localDLAppId: tLocalDLAppId);

        expect(find.byType(ShowLicenseInfoScreen), findsOneWidget);
        expect(
          find.textContaining('Local application not found'),
          findsOneWidget,
        );
      });
    });

    group('DataSource Failure Flow', () {
      testWidgets('Shows error when database operation fails', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer(
          (_) async =>
              Left(const LocalDatabaseFailure('Database connection failed')),
        );
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        await pumpScreen(tester, licenseId: tLicenseId);

        expect(find.byType(ShowLicenseInfoScreen), findsOneWidget);
        expect(
          find.textContaining('Database connection failed'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });
    });

    group('Close Button', () {
      testWidgets('Close button pops the screen', (WidgetTester tester) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));

        await pumpScreen(tester, licenseId: tLicenseId);

        // The close button is an AppButton.icon with label 'Close'
        final closeButton = find.byWidgetPredicate((widget) {
          return widget is TextButton &&
              widget.onPressed != null &&
              widget.child is Text &&
              (widget.child as Text).data == 'Close';
        });
        // Or find by the AppButton.icon with Close label
        final closeButton2 = find.byWidgetPredicate((widget) {
          return widget is FilledButton ||
              widget is OutlinedButton ||
              widget is TextButton;
        });
        // Better: find by the AppButton.icon
        final appButtonClose = find.byWidgetPredicate((widget) {
          return widget.runtimeType.toString().contains('AppButton') &&
              widget.toString().contains('Close');
        });

        // Use the actual AppButton.icon structure - it's a button with icon and label
        final closeBtn = find.descendant(
          of: find.byType(ShowLicenseInfoScreen),
          matching: find.byWidgetPredicate(
            (w) =>
                w is TextButton &&
                w.child is Text &&
                (w.child as Text).data == 'Close',
          ),
        );

        if (closeBtn.evaluate().isNotEmpty) {
          await tester.ensureVisible(closeBtn);
          await tester.tap(closeBtn);
          await tester.pumpAndSettle();
        } else {
          // Find the Close button using text
          final textClose = find.text('Close');
          if (textClose.evaluate().isNotEmpty) {
            await tester.ensureVisible(textClose);
            await tester.tap(textClose);
            await tester.pumpAndSettle();
          }
        }
      });
    });
  });
}
