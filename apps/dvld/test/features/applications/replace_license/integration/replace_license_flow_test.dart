import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/replace_license/domain/repositories/replace_license_repository.dart';
import 'package:dvld/features/applications/replace_license/domain/use_cases/create_replace_license_use_case.dart';
import 'package:dvld/features/applications/replace_license/domain/use_cases/init_replace_license_use_case.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/replace_license_screen.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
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
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockReplaceLicenseRepository extends Mock
    implements ReplaceLicenseRepository {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockApplicationTypesRepository extends Mock
    implements ApplicationTypesRepository {}

class MockLoginRepository extends Mock implements LoginRepository {}

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

class MockAppDatabase extends Mock {}

void main() {
  late MockReplaceLicenseRepository mockReplaceLicenseRepository;
  late MockLicenseRepository mockLicenseRepository;
  late MockApplicationTypesRepository mockApplicationTypesRepository;
  late MockLoginRepository mockLoginRepository;
  late MockDetainLicensesRepository mockDetainLicensesRepository;
  late GoRouter testRouter;

  const tOldLicenseId = 123;
  const tReason = IssueReason.replacementForDamaged;
  const tApplicationFees = 50.0;

  final tReplaceLicenseParam = (
    oldLicenseId: tOldLicenseId,
    reason: tReason,
    createdByUserId: 42,
    applicationFee: tApplicationFees,
  );

  final tReplaceLicenseResult = (applicationId: 456, newLicenseId: 789);

  final tLicenseEntity = LicenseEntity(
    licenseID: tOldLicenseId,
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
    licenseID: tOldLicenseId,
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

  final tLoginEntity = LoginEntity(
    userId: 42,
    userName: 'test_user',
    personId: 100,
    isActive: true,
    password: 'password',
  );

  final tApplicationTypeEntity = ApplicationTypeEntity(
    applicationTypeId: tReason.applicationType.value,
    applicationTypeTitle: 'Replacement For Damaged',
    applicationTypeFees: tApplicationFees,
  );

  setUpAll(() {
    registerFallbackValue(tLicenseEntity);
    registerFallbackValue(tLicenseDetailsEntity);
    registerFallbackValue(tLoginEntity);
    registerFallbackValue(tReplaceLicenseParam);
    registerFallbackValue(tReplaceLicenseResult);
    registerFallbackValue(IssueReason.firstTime);
    registerFallbackValue(0);
    registerFallbackValue(0.0);
    registerFallbackValue(tApplicationTypeEntity);
  });

  setUp(() {
    mockReplaceLicenseRepository = MockReplaceLicenseRepository();
    mockLicenseRepository = MockLicenseRepository();
    mockApplicationTypesRepository = MockApplicationTypesRepository();
    mockLoginRepository = MockLoginRepository();
    mockDetainLicensesRepository = MockDetainLicensesRepository();

    di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    // Replace License dependencies
    di.getIt.registerSingleton<ReplaceLicenseRepository>(
      mockReplaceLicenseRepository,
    );
    di.getIt.registerLazySingleton<CreateReplaceLicenseUseCase>(
      () => CreateReplaceLicenseUseCase(di.getIt<ReplaceLicenseRepository>()),
    );

    // License Core dependencies
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepository);

    // Application Types dependencies
    di.getIt.registerSingleton<ApplicationTypesRepository>(
      mockApplicationTypesRepository,
    );
    di.getIt.registerLazySingleton<GetApplicationTypesInfoByIDUseCase>(
      () => GetApplicationTypesInfoByIDUseCase(
        di.getIt<ApplicationTypesRepository>(),
      ),
    );

    // Login dependencies (for GetDataSharedPrefUseCase)
    di.getIt.registerSingleton<LoginRepository>(mockLoginRepository);
    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );

    // Detain Licenses dependencies (for IsLicenseDetainedUseCase)
    di.getIt.registerSingleton<DetainLicensesRepository>(
      mockDetainLicensesRepository,
    );
    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );

    // Use Cases
    di.getIt.registerLazySingleton<InitReplaceLicenseUseCase>(
      () => InitReplaceLicenseUseCase(
        di.getIt<LicenseRepository>(),
        di.getIt<GetDataSharedPrefUseCase>(),
      ),
    );
    di.getIt.registerLazySingleton<FetchLicenseDetailsInfoByIdUseCase>(
      () => FetchLicenseDetailsInfoByIdUseCase(
        di.getIt<LicenseRepository>(),
        di.getIt<IsLicenseDetainedUseCase>(),
      ),
    );

    // Cubits
    di.getIt.registerFactory<DriverLicenseInfoWithFilterCubit>(
      () => DriverLicenseInfoWithFilterCubit(
        di.getIt<FetchLicenseDetailsInfoByIdUseCase>(),
      ),
    );
    di.getIt.registerFactory<ReplaceLicenseCubit>(
      () => ReplaceLicenseCubit(
        di.getIt<InitReplaceLicenseUseCase>(),
        di.getIt<CreateReplaceLicenseUseCase>(),
        di.getIt<GetApplicationTypesInfoByIDUseCase>(),
      ),
    );

    // Test Router
    testRouter = GoRouter(
      initialLocation: DRoutes.replaceLicenseAppScreen,
      routes: [
        GoRoute(
          path: DRoutes.replaceLicenseAppScreen,
          name: DRoutes.replaceLicenseAppScreen,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    di.getIt<DriverLicenseInfoWithFilterCubit>(),
              ),
              BlocProvider(
                create: (context) => di.getIt<ReplaceLicenseCubit>(),
              ),
            ],
            child: const ReplaceLicenseScreen(),
          ),
        ),
        // Dummy route for ShowLicenseInfoScreen navigation
        GoRoute(
          path: DRoutes.showLicenseInfoScreen,
          name: DRoutes.showLicenseInfoScreen,
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Show License Info Screen')),
          ),
        ),
      ],
    );
  });

  tearDown(() {
    di.getIt.reset();
  });

  Future<void> pumpReplaceLicenseScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Ignore layout overflow errors in tests
    FlutterError.onError = (_) => null;

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: testRouter, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
  }

  DriverLicenseInfoWithFilterCubit getFilterCubit(WidgetTester tester) {
    final element = tester.element(
      find.byType(DriverLicenseInfoWithFilterSelector),
    );
    return BlocProvider.of<DriverLicenseInfoWithFilterCubit>(element);
  }

  group('Replace License Feature - Integration Tests', () {
    group('Happy Path', () {
      testWidgets(
        'Complete license replacement flow - search license, select reason, issue replacement',
        (WidgetTester tester) async {
          // Setup mocks - LicenseRepository
          when(
            () => mockLicenseRepository.fetchLicenseInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseEntity));
          when(
            () => mockLoginRepository.getStoredCredentials(
              key: any(named: 'key'),
            ),
          ).thenAnswer((_) async => tLoginEntity);
          when(
            () => mockApplicationTypesRepository.getApplicationTypeInfoByID(
              applicationType: tReason.applicationType.value,
            ),
          ).thenAnswer((_) async => Right(tApplicationTypeEntity));
          when(
            () => mockDetainLicensesRepository.isLicenseDetained(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer((_) async => Right(false));
          when(
            () => mockLicenseRepository.fetchLicenseDetailsInfoById(
              licenseId: tOldLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
          // ReplaceLicenseRepository
          when(
            () => mockReplaceLicenseRepository.createReplaceLicense(
              licenseParam: tReplaceLicenseParam,
            ),
          ).thenAnswer((_) async => Right(tReplaceLicenseResult));

          await pumpReplaceLicenseScreen(tester);

          expect(find.byType(ReplaceLicenseScreen), findsOneWidget);
          expect(find.text('Replace Lost or Damaged License'), findsOneWidget);

          final filterCubit = getFilterCubit(tester);
          await filterCubit.findLicenseDetailsInfoById(
            licenseId: tOldLicenseId,
          );
          await tester.pumpAndSettle();

          expect(find.text('Replacement Reason'), findsOneWidget);
          expect(find.text('Replacement For Damaged'), findsOneWidget);
          expect(find.text('Replacement For Lost'), findsOneWidget);

          // Tap on "Replacement For Damaged" to keep the default reason
          await tester.tap(find.text('Replacement For Damaged').first);
          await tester.pumpAndSettle();

          expect(find.text('Issue Replacement'), findsOneWidget);

          await tester.tap(find.text('Issue Replacement'));
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsOneWidget);
          expect(find.text('Confirmation'), findsOneWidget);
          expect(
            find.text('Are you sure you want to replace this license?'),
            findsOneWidget,
          );

          await tester.tap(find.text('Yes'));
          await tester.pumpAndSettle();

          verify(
            () => mockReplaceLicenseRepository.createReplaceLicense(
              licenseParam: tReplaceLicenseParam,
            ),
          ).called(1);
        },
      );
    });

    group('Business Validation', () {
      testWidgets('Shows error when selected license is inactive', (
        WidgetTester tester,
      ) async {
        final inactiveLicenseEntity = tLicenseEntity.copyWith(isActive: false);

        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(inactiveLicenseEntity));
        when(
          () => mockLoginRepository.getStoredCredentials(key: any()),
        ).thenAnswer((_) async => tLoginEntity);
        when(
          () => mockApplicationTypesRepository.getApplicationTypeInfoByID(
            applicationType: tReason.applicationType.value,
          ),
        ).thenAnswer((_) async => Right(tApplicationTypeEntity));
        when(
          () => mockDetainLicensesRepository.isLicenseDetained(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(false));
        when(
          () => mockLicenseRepository.fetchLicenseDetailsInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));

        await pumpReplaceLicenseScreen(tester);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tOldLicenseId);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Issue Replacement'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Failure'), findsOneWidget);
      });
    });

    group('DataSource Failure', () {
      testWidgets('Shows error when database operation fails', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepository.fetchLicenseInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () =>
              mockLoginRepository.getStoredCredentials(key: any(named: 'key')),
        ).thenAnswer((_) async => tLoginEntity);
        when(
          () => mockApplicationTypesRepository.getApplicationTypeInfoByID(
            applicationType: tReason.applicationType.value,
          ),
        ).thenAnswer((_) async => Right(tApplicationTypeEntity));
        when(
          () => mockDetainLicensesRepository.isLicenseDetained(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(false));
        when(
          () => mockLicenseRepository.fetchLicenseDetailsInfoById(
            licenseId: tOldLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(
          () => mockReplaceLicenseRepository.createReplaceLicense(
            licenseParam: any(named: 'licenseParam'),
          ),
        ).thenAnswer(
          (_) async =>
              Left(const UnexpectedFailure('Database connection failed')),
        );

        await pumpReplaceLicenseScreen(tester);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tOldLicenseId);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Issue Replacement'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Failure'), findsOneWidget);
      });
    });
  });
}
