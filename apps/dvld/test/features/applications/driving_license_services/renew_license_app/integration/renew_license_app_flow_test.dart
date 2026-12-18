import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_license_class_by_license_class_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/repositories/renew_license_repository.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/use_case/init_renew_license_app_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/use_case/renew_license_app_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/ui/logic/renew_license_app_cubit/renew_license_app_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/ui/renew_license_app_screen.dart';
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
import 'package:material_ui/material_ui.dart' as mui;
import 'package:mocktail/mocktail.dart';

class MockRenewLicenseRepository extends Mock implements RenewLicenseRepository {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockGetLicenseClassByLicenseClassIdUseCase extends Mock
    implements GetLicenseClassByLicenseClassIdUseCase {}

class MockGetApplicationTypesInfoByIDUseCase extends Mock
    implements GetApplicationTypesInfoByIDUseCase {}

class MockLoginRepository extends Mock implements LoginRepository {}

class MockDetainLicensesRepository extends Mock implements DetainLicensesRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockRenewLicenseRepository mockRenewLicenseRepository;
  late MockLicenseRepository mockLicenseRepository;
  late MockGetLicenseClassByLicenseClassIdUseCase mockGetLicenseClassUseCase;
  late MockGetApplicationTypesInfoByIDUseCase mockGetAppTypesUseCase;
  late MockLoginRepository mockLoginRepository;
  late MockDetainLicensesRepository mockDetainLicensesRepository;
  late GoRouter testRouter;

  const tOldLicenseId = 123;
  const tApplicationFees = 50.0;
  const tRenewResult = (applicationId: 456, newLicenseId: 789);

  final tLicenseEntity = LicenseEntity(
    licenseID: tOldLicenseId,
    applicationId: 10,
    driverId: 100,
    licenseClass: 3,
    issueDate: DateTime(2015, 1, 15),
    expirationDate: DateTime(2020, 1, 15), // Expired
    notes: 'Test license',
    paidFees: 100.0,
    isActive: true,
    issueReason: IssueReason.firstTime,
    createdByUserId: 5,
  );

  final tLicenseClassEntity = const LicenseClassEntity(
    licenseClassId: 3,
    className: 'Class 3',
    classDescription: 'Class 3 description',
    minimumAllowedAge: 18,
    defaultValidityLength: 5,
    classFees: tApplicationFees,
  );

  final tLoginEntity = const LoginEntity(
    userId: 42,
    personId: 100,
    userName: 'test_user',
    password: 'password',
    isActive: true,
  );

  final tApplicationTypeEntity = const ApplicationTypeEntity(
    applicationTypeId: 2,
    applicationTypeTitle: 'Renew Driving License',
    applicationTypeFees: tApplicationFees,
  );

  final tLicenseDetailsEntity = LicenseDetailsEntity(
    licenseID: tOldLicenseId,
    className: 'Class 3',
    nationalNo: '123456789',
    issueDate: DateTime(2015, 1, 15),
    expirationDate: DateTime(2020, 1, 15),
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
    registerFallbackValue(tLicenseEntity);
    registerFallbackValue(tLicenseDetailsEntity);
    registerFallbackValue(tLoginEntity);
    registerFallbackValue(tApplicationTypeEntity);
    registerFallbackValue(const (
      oldLicenseId: 0,
      createdByUserId: 0,
      applicationFee: 0.0,
      notes: null,
    ));
    registerFallbackValue(0);
    registerFallbackValue(0.0);
  });

  setUp(() async {
    mockRenewLicenseRepository = MockRenewLicenseRepository();
    mockLicenseRepository = MockLicenseRepository();
    mockGetLicenseClassUseCase = MockGetLicenseClassByLicenseClassIdUseCase();
    mockGetAppTypesUseCase = MockGetApplicationTypesInfoByIDUseCase();
    mockLoginRepository = MockLoginRepository();
    mockDetainLicensesRepository = MockDetainLicensesRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    // Repositories
    di.getIt.registerSingleton<RenewLicenseRepository>(mockRenewLicenseRepository);
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepository);
    di.getIt.registerSingleton<LoginRepository>(mockLoginRepository);
    di.getIt.registerSingleton<DetainLicensesRepository>(mockDetainLicensesRepository);

    // Use cases
    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );
    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );
    di.getIt.registerLazySingleton<GetLicenseClassByLicenseClassIdUseCase>(
      () => mockGetLicenseClassUseCase,
    );
    di.getIt.registerLazySingleton<GetApplicationTypesInfoByIDUseCase>(
      () => mockGetAppTypesUseCase,
    );
    di.getIt.registerLazySingleton<InitRenewLicenseAppUseCase>(
      () => InitRenewLicenseAppUseCase(
        di.getIt<GetApplicationTypesInfoByIDUseCase>(),
        di.getIt<GetLicenseClassByLicenseClassIdUseCase>(),
        di.getIt<LicenseRepository>(),
        di.getIt<GetDataSharedPrefUseCase>(),
      ),
    );
    di.getIt.registerLazySingleton<RenewLicenseAppUseCase>(
      () => RenewLicenseAppUseCase(di.getIt<RenewLicenseRepository>()),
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
    di.getIt.registerFactory<RenewLicenseAppCubit>(
      () => RenewLicenseAppCubit(
        di.getIt<InitRenewLicenseAppUseCase>(),
        di.getIt<RenewLicenseAppUseCase>(),
      ),
    );

    // Test Router
    testRouter = GoRouter(
      initialLocation: DRoutes.renewLicenseAppScreen,
      routes: [
        GoRoute(
          path: DRoutes.renewLicenseAppScreen,
          name: DRoutes.renewLicenseAppScreen,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => di.getIt<DriverLicenseInfoWithFilterCubit>(),
              ),
              BlocProvider(
                create: (context) => di.getIt<RenewLicenseAppCubit>(),
              ),
            ],
            child: const RenewLicenseAppScreen(),
          ),
        ),
        GoRoute(
          path: DRoutes.showLicenseInfoScreen,
          name: DRoutes.showLicenseInfoScreen,
          builder: (context, state) => const mui.Scaffold(
            body: mui.Center(child: mui.Text('Show License Info Screen')),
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
    final element = tester.element(find.byType(DriverLicenseInfoWithFilterSelector));
    return BlocProvider.of<DriverLicenseInfoWithFilterCubit>(element);
  }

  group('Renew License Feature - End-to-End Flow Tests', () {
    group('Happy Path', () {
      testWidgets(
        'Complete license renewal flow - search expired license, verify info, renew license',
        (WidgetTester tester) async {
          when(() => mockLicenseRepository.fetchLicenseInfoById(licenseId: tOldLicenseId))
              .thenAnswer((_) async => Right(tLicenseEntity));
          when(() => mockGetLicenseClassUseCase.call(tLicenseEntity.licenseClass))
              .thenAnswer((_) async => Right(tLicenseClassEntity));
          when(() => mockGetAppTypesUseCase.call(any()))
              .thenAnswer((_) async => Right(tApplicationTypeEntity));
          when(() => mockLoginRepository.getStoredCredentials(key: any(named: 'key')))
              .thenAnswer((_) async => tLoginEntity);
          when(() => mockDetainLicensesRepository.isLicenseDetained(licenseId: tOldLicenseId))
              .thenAnswer((_) async => const Right(false));
          when(() => mockLicenseRepository.fetchLicenseDetailsInfoById(licenseId: tOldLicenseId))
              .thenAnswer((_) async => Right(tLicenseDetailsEntity));
          when(() => mockRenewLicenseRepository.createRenewLicense(licenseParam: any(named: 'licenseParam')))
              .thenAnswer((_) async => Right(tRenewResult));

          await pumpScreen(tester);

          expect(find.byType(RenewLicenseAppScreen), findsOneWidget);
          expect(find.text('Renew License Application'), findsOneWidget);

          final filterCubit = getFilterCubit(tester);
          await filterCubit.findLicenseDetailsInfoById(licenseId: tOldLicenseId);
          await tester.pumpAndSettle();

          expect(find.text('Application New License Info'), findsOneWidget);

          // Scroll to Renew License button and tap
          final renewButton = find.widgetWithText(AppButton, 'Renew License');
          await tester.ensureVisible(renewButton);
          await tester.tap(renewButton);
          await tester.pumpAndSettle();

          expect(find.byType(mui.AlertDialog), findsOneWidget);
          expect(find.text('Confirmation'), findsOneWidget);
          expect(find.text('Are you sure you want to renew this license?'), findsOneWidget);

          await tester.tap(find.text('Yes'));
          await tester.pumpAndSettle();

          verify(() => mockRenewLicenseRepository.createRenewLicense(licenseParam: any(named: 'licenseParam'))).called(1);
        },
      );
    });

    group('Business Validation Flow', () {
      testWidgets('Shows error when selected license is not yet expired', (WidgetTester tester) async {
        final notExpiredLicense = tLicenseEntity.copyWith(
          expirationDate: DateTime(2030, 1, 15),
        );

        when(() => mockLicenseRepository.fetchLicenseInfoById(licenseId: tOldLicenseId))
            .thenAnswer((_) async => Right(notExpiredLicense));
        when(() => mockGetLicenseClassUseCase.call(notExpiredLicense.licenseClass))
            .thenAnswer((_) async => Right(tLicenseClassEntity));
        when(() => mockGetAppTypesUseCase.call(any()))
            .thenAnswer((_) async => Right(tApplicationTypeEntity));
        when(() => mockLoginRepository.getStoredCredentials(key: any(named: 'key')))
            .thenAnswer((_) async => tLoginEntity);
        when(() => mockDetainLicensesRepository.isLicenseDetained(licenseId: tOldLicenseId))
            .thenAnswer((_) async => const Right(false));
        when(() => mockLicenseRepository.fetchLicenseDetailsInfoById(licenseId: tOldLicenseId))
            .thenAnswer((_) async => Right(tLicenseDetailsEntity));

        await pumpScreen(tester);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tOldLicenseId);
        await tester.pumpAndSettle();

        // Should show warning or error message about license not yet expired
        expect(find.textContaining('not yet expiared'), findsWidgets);
      });
    });

    group('DataSource Failure Flow', () {
      testWidgets('Shows error when renew database operation fails', (WidgetTester tester) async {
        when(() => mockLicenseRepository.fetchLicenseInfoById(licenseId: tOldLicenseId))
            .thenAnswer((_) async => Right(tLicenseEntity));
        when(() => mockGetLicenseClassUseCase.call(tLicenseEntity.licenseClass))
            .thenAnswer((_) async => Right(tLicenseClassEntity));
        when(() => mockGetAppTypesUseCase.call(any()))
            .thenAnswer((_) async => Right(tApplicationTypeEntity));
        when(() => mockLoginRepository.getStoredCredentials(key: any(named: 'key')))
            .thenAnswer((_) async => tLoginEntity);
        when(() => mockDetainLicensesRepository.isLicenseDetained(licenseId: tOldLicenseId))
            .thenAnswer((_) async => const Right(false));
        when(() => mockLicenseRepository.fetchLicenseDetailsInfoById(licenseId: tOldLicenseId))
            .thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(() => mockRenewLicenseRepository.createRenewLicense(licenseParam: any(named: 'licenseParam')))
            .thenAnswer((_) async => Left(const LocalDatabaseFailure('Database renewal failed')));

        await pumpScreen(tester);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tOldLicenseId);
        await tester.pumpAndSettle();

        final renewButton = find.widgetWithText(AppButton, 'Renew License');
        await tester.ensureVisible(renewButton);
        await tester.tap(renewButton);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        expect(find.byType(mui.AlertDialog), findsOneWidget);
        expect(find.text('Database renewal failed'), findsOneWidget);
      });
    });
  });
}
