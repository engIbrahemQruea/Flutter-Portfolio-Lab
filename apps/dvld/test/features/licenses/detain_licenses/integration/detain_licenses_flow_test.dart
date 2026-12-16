import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/add_detain_license_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/detain_license_screen.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/logic/detain_license_cubit/detain_license_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/logic/driver_license_info_with_filter_cubit/driver_license_info_with_filter_cubit.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_repository/login_repository.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:mocktail/mocktail.dart';

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

class MockLoginRepository extends Mock implements LoginRepository {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockDetainLicensesRepository mockDetainRepo;
  late MockLoginRepository mockLoginRepo;
  late MockLicenseRepository mockLicenseRepo;
  late GoRouter testRouter;

  const tLicenseId = 123;
  const tDetainId = 456;

  final tLoginEntity = const LoginEntity(
    userId: 42,
    personId: 100,
    userName: 'test_user',
    password: 'password',
    isActive: true,
  );

  final tLicenseEntity = LicenseEntity(
    licenseID: tLicenseId,
    applicationId: 10,
    driverId: 100,
    licenseClass: 3,
    issueDate: DateTime(2020, 1, 15),
    expirationDate: DateTime(2025, 1, 15),
    notes: 'Test license',
    paidFees: 100.0,
    isActive: true,
    issueReason: IssueReason.firstTime,
    createdByUserId: 5,
  );

  final tLicenseDetailsEntity = LicenseDetailsEntity(
    licenseID: tLicenseId,
    className: 'Class 3',
    nationalNo: '123456789',
    issueDate: DateTime(2020, 1, 15),
    expirationDate: DateTime(2025, 1, 15),
    isActive: true,
    notes: 'Test license',
    issueReason: IssueReason.firstTime.value,
    driverID: 100,
    fullName: 'John Doe',
    gender: 1,
    dateOfBirth: DateTime(1990, 1, 1),
    imagePath: null,
    isDetained: false,
  );

  setUpAll(() {
    registerFallbackValue(tLoginEntity);
    registerFallbackValue(
      DetainLicensesEntity(
        licenseID: 0,
        fineFees: 0.0,
        detainDate: DateTime(2024),
        createdByUserID: 0,
      ),
    );
  });

  setUp(() async {
    mockDetainRepo = MockDetainLicensesRepository();
    mockLoginRepo = MockLoginRepository();
    mockLicenseRepo = MockLicenseRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    di.getIt.registerSingleton<DetainLicensesRepository>(mockDetainRepo);
    di.getIt.registerSingleton<LoginRepository>(mockLoginRepo);
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepo);

    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );
    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );
    di.getIt.registerLazySingleton<AddDetainLicenseUseCase>(
      () => AddDetainLicenseUseCase(di.getIt<DetainLicensesRepository>()),
    );
    di.getIt.registerLazySingleton<FetchLicenseDetailsInfoByIdUseCase>(
      () => FetchLicenseDetailsInfoByIdUseCase(
        di.getIt<LicenseRepository>(),
        di.getIt<IsLicenseDetainedUseCase>(),
      ),
    );

    di.getIt.registerFactory<DriverLicenseInfoWithFilterCubit>(
      () => DriverLicenseInfoWithFilterCubit(
        di.getIt<FetchLicenseDetailsInfoByIdUseCase>(),
      ),
    );
    di.getIt.registerFactory<DetainLicenseCubit>(
      () => DetainLicenseCubit(
        di.getIt<GetDataSharedPrefUseCase>(),
        di.getIt<IsLicenseDetainedUseCase>(),
        di.getIt<AddDetainLicenseUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.detainLicenseScreen,
      routes: [
        GoRoute(
          path: DRoutes.detainLicenseScreen,
          name: DRoutes.detainLicenseScreen,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    di.getIt<DriverLicenseInfoWithFilterCubit>(),
              ),
              BlocProvider(
                create: (context) =>
                    di.getIt<DetainLicenseCubit>()..initialize(),
              ),
            ],
            child: const DetainLicenseScreen(),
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
      mui.MaterialApp.router(
        routerConfig: testRouter,
        theme: mui.ThemeData.light(),
      ),
    );
    await tester.pumpAndSettle();
  }

  DriverLicenseInfoWithFilterCubit getFilterCubit(WidgetTester tester) {
    final element = tester.element(
      find.byType(DriverLicenseInfoWithFilterSelector),
    );
    return BlocProvider.of<DriverLicenseInfoWithFilterCubit>(element);
  }

  group('Detain Licenses Feature - End-to-End Flow Tests', () {
    testWidgets(
      'Complete license detain flow - search license, enter fine fees, detain license',
      (WidgetTester tester) async {
        when(
          () =>
              mockLoginRepo.getStoredCredentials(key: sharedPrefKeyCurrentUser),
        ).thenAnswer((_) async => tLoginEntity);
        when(
          () => mockLicenseRepo.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(
          () => mockDetainRepo.addNewDetainLicense(
            detainLicensesEntity: any(named: 'detainLicensesEntity'),
          ),
        ).thenAnswer((_) async => const Right(tDetainId));

        await pumpScreen(tester);

        expect(find.byType(DetainLicenseScreen), findsOneWidget);
        expect(find.text('Detain License'), findsWidgets);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
        await tester.pumpAndSettle();

        // Enter fine fees
        await tester.enterText(find.byType(mui.TextField).last, '50.0');
        await tester.pumpAndSettle();

        // Scroll and tap Detain button
        await tester.drag(
          find.byType(mui.SingleChildScrollView).first,
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();

        final detainButton = find.widgetWithText(AppButton, 'Detain');
        await tester.tap(detainButton);
        await tester.pumpAndSettle();

        expect(find.byType(mui.AlertDialog), findsOneWidget);
        expect(find.text('Confirm'), findsOneWidget);

        await tester.tap(find.text('Confirm Detain License'));
        await tester.pumpAndSettle();

        verify(
          () => mockDetainRepo.addNewDetainLicense(
            detainLicensesEntity: any(named: 'detainLicensesEntity'),
          ),
        ).called(1);
      },
    );

    testWidgets('Shows error when selected license is already detained', (
      WidgetTester tester,
    ) async {
      when(
        () => mockLoginRepo.getStoredCredentials(key: sharedPrefKeyCurrentUser),
      ).thenAnswer((_) async => tLoginEntity);
      when(
        () => mockLicenseRepo.fetchLicenseInfoById(licenseId: tLicenseId),
      ).thenAnswer((_) async => Right(tLicenseEntity));
      when(
        () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
      ).thenAnswer((_) async => const Right(true));
      when(
        () =>
            mockLicenseRepo.fetchLicenseDetailsInfoById(licenseId: tLicenseId),
      ).thenAnswer((_) async => Right(tLicenseDetailsEntity));

      await pumpScreen(tester);

      final filterCubit = getFilterCubit(tester);
      await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
      await tester.pumpAndSettle();

      expect(find.byType(mui.AlertDialog), findsOneWidget);
      expect(find.text('Warning'), findsOneWidget);
    });
  });
}
