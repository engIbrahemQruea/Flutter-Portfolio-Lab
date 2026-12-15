import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/release_detained_license/domain/repositories/release_detained_license_repository.dart';
import 'package:dvld/features/applications/release_detained_license/domain/use_case/get_release_details_use_case.dart';
import 'package:dvld/features/applications/release_detained_license/domain/use_case/release_detained_license_use_case.dart';
import 'package:dvld/features/applications/release_detained_license/ui/logic/release_detained_license_cubit/release_detained_license_cubit.dart';
import 'package:dvld/features/applications/release_detained_license/ui/screen/release_detained_license_screen.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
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
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:mocktail/mocktail.dart';

class MockReleaseDetainedLicenseRepository extends Mock implements ReleaseDetainedLicenseRepository {}

class MockDetainLicensesRepository extends Mock implements DetainLicensesRepository {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockApplicationTypesRepository extends Mock implements ApplicationTypesRepository {}

class MockLoginRepository extends Mock implements LoginRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MockReleaseDetainedLicenseRepository mockReleaseDetainedLicenseRepository;
  late MockDetainLicensesRepository mockDetainLicensesRepository;
  late MockLicenseRepository mockLicenseRepository;
  late MockApplicationTypesRepository mockApplicationTypesRepository;
  late MockLoginRepository mockLoginRepository;
  late MockUserRepository mockUserRepository;
  late GoRouter testRouter;

  const tLicenseId = 123;
  const tDetainId = 10;
  const tUserId = 5;
  const tApplicationFees = 30.0;
  const tFineFees = 50.0;
  const tNewApplicationId = 456;

  final tDetainLicense = DetainLicensesEntity(
    detainLicenseID: tDetainId,
    licenseID: tLicenseId,
    fineFees: tFineFees,
    detainDate: DateTime(2024, 1, 15),
    isReleased: 0,
    createdByUserID: tUserId,
    releaseDate: null,
    releasedByUserID: null,
    releasedByApplicationID: null,
  );

  final tLoginEntity = const LoginEntity(
    userId: 42,
    personId: 100,
    userName: 'test_user',
    password: 'password',
    isActive: true,
  );

  final tUserEntity = const UserEntity(
    userID: tUserId,
    personID: 50,
    userName: 'detain_user',
    password: 'detain_pass',
    isActive: true,
  );

  final tApplicationTypeEntity = ApplicationTypeEntity(
    applicationTypeId: 5,
    applicationTypeTitle: 'Release Detained Local Driving License',
    applicationTypeFees: tApplicationFees,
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
    isDetained: true,
  );

  setUpAll(() {
    registerFallbackValue(tLicenseEntity);
    registerFallbackValue(tLicenseDetailsEntity);
    registerFallbackValue(tLoginEntity);
    registerFallbackValue(tDetainLicense);
    registerFallbackValue(tUserEntity);
    registerFallbackValue(tApplicationTypeEntity);
    registerFallbackValue((
      detainId: 0,
      releaseByUserId: 0,
      applicationTypeFees: 0.0,
    ));
    registerFallbackValue(0);
    registerFallbackValue(0.0);
  });

  setUp(() async {
    mockReleaseDetainedLicenseRepository = MockReleaseDetainedLicenseRepository();
    mockDetainLicensesRepository = MockDetainLicensesRepository();
    mockLicenseRepository = MockLicenseRepository();
    mockApplicationTypesRepository = MockApplicationTypesRepository();
    mockLoginRepository = MockLoginRepository();
    mockUserRepository = MockUserRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    // Repositories
    di.getIt.registerSingleton<ReleaseDetainedLicenseRepository>(mockReleaseDetainedLicenseRepository);
    di.getIt.registerSingleton<DetainLicensesRepository>(mockDetainLicensesRepository);
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepository);
    di.getIt.registerSingleton<ApplicationTypesRepository>(mockApplicationTypesRepository);
    di.getIt.registerSingleton<LoginRepository>(mockLoginRepository);
    di.getIt.registerSingleton<UserRepository>(mockUserRepository);

    // Use cases
    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );
    di.getIt.registerLazySingleton<GetApplicationTypesInfoByIDUseCase>(
      () => GetApplicationTypesInfoByIDUseCase(di.getIt<ApplicationTypesRepository>()),
    );
    di.getIt.registerLazySingleton<GetUserInfoByUserIdUseCase>(
      () => GetUserInfoByUserIdUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );
    di.getIt.registerLazySingleton<GetReleaseDetailsUseCase>(
      () => GetReleaseDetailsUseCase(
        di.getIt<DetainLicensesRepository>(),
        di.getIt<GetUserInfoByUserIdUseCase>(),
        di.getIt<GetDataSharedPrefUseCase>(),
        di.getIt<GetApplicationTypesInfoByIDUseCase>(),
      ),
    );
    di.getIt.registerLazySingleton<ReleaseDetainedLicenseUseCase>(
      () => ReleaseDetainedLicenseUseCase(di.getIt<ReleaseDetainedLicenseRepository>()),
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
    di.getIt.registerFactory<ReleaseDetainedLicenseCubit>(
      () => ReleaseDetainedLicenseCubit(
        di.getIt<GetReleaseDetailsUseCase>(),
        di.getIt<IsLicenseDetainedUseCase>(),
        di.getIt<ReleaseDetainedLicenseUseCase>(),
      ),
    );

    // Test Router
    testRouter = GoRouter(
      initialLocation: DRoutes.releaseDetainedLicenseScreen,
      routes: [
        GoRoute(
          path: DRoutes.releaseDetainedLicenseScreen,
          name: DRoutes.releaseDetainedLicenseScreen,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => di.getIt<DriverLicenseInfoWithFilterCubit>(),
              ),
              BlocProvider(
                create: (context) => di.getIt<ReleaseDetainedLicenseCubit>(),
              ),
            ],
            child: const ReleaseDetainedLicenseScreen(),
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

  group('Release Detained License Feature - Integration Tests', () {
    group('Happy Path', () {
      testWidgets(
        'Complete license release flow - search detained license, verify info, confirm release',
        (WidgetTester tester) async {
          when(() => mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId))
              .thenAnswer((_) async => Right(tLicenseEntity));
          when(() => mockDetainLicensesRepository.isLicenseDetained(licenseId: tLicenseId))
              .thenAnswer((_) async => const Right(true));
          when(() => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(licenseId: tLicenseId))
              .thenAnswer((_) async => Right(tDetainLicense));
          when(() => mockLoginRepository.getStoredCredentials(key: any(named: 'key')))
              .thenAnswer((_) async => tLoginEntity);
          when(() => mockApplicationTypesRepository.getApplicationTypeInfoByID(
                applicationType: any(named: 'applicationType'),
              ))
              .thenAnswer((_) async => Right(tApplicationTypeEntity));
          when(() => mockUserRepository.getUserInfoByUserID(userID: tUserId))
              .thenAnswer((_) async => Right(tUserEntity));
          when(() => mockLicenseRepository.fetchLicenseDetailsInfoById(licenseId: tLicenseId))
              .thenAnswer((_) async => Right(tLicenseDetailsEntity));
          when(() => mockReleaseDetainedLicenseRepository.releaseDetainedLicense(params: any(named: 'params')))
              .thenAnswer((_) async => const Right(tNewApplicationId));

          await pumpScreen(tester);

          expect(find.byType(ReleaseDetainedLicenseScreen), findsOneWidget);
          expect(find.text('Release Detained License'), findsOneWidget);

          final filterCubit = getFilterCubit(tester);
          await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
          await tester.pumpAndSettle();

          expect(find.text('Detain Info'), findsOneWidget);

          final releaseButton = find.widgetWithText(AppButton, 'Release');
          await tester.ensureVisible(releaseButton);
          await tester.tap(releaseButton);
          await tester.pumpAndSettle();

          expect(find.byType(mui.AlertDialog), findsOneWidget);
          expect(find.text('Confirm'), findsOneWidget);
          expect(find.text('Are you sure you want to release this detained license?'), findsOneWidget);

          await tester.tap(find.text('Confirm Release License'));
          await tester.pumpAndSettle();

          expect(find.byType(mui.AlertDialog), findsOneWidget);
          expect(find.text('Success'), findsOneWidget);
          expect(find.text('License released successfully'), findsOneWidget);

          verify(() => mockReleaseDetainedLicenseRepository.releaseDetainedLicense(
                params: any(named: 'params'),
              )).called(1);
        },
      );
    });

    group('Business Validation Flow', () {
      testWidgets('Shows warning when selected license is not detained', (WidgetTester tester) async {
        when(() => mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId))
            .thenAnswer((_) async => Right(tLicenseEntity));
        when(() => mockDetainLicensesRepository.isLicenseDetained(licenseId: tLicenseId))
            .thenAnswer((_) async => const Right(false));
        when(() => mockLicenseRepository.fetchLicenseDetailsInfoById(licenseId: tLicenseId))
            .thenAnswer((_) async => Right(tLicenseDetailsEntity));

        await pumpScreen(tester);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
        await tester.pumpAndSettle();

        expect(find.byType(mui.AlertDialog), findsOneWidget);
        expect(find.text('Warning'), findsOneWidget);
      });
    });

    group('DataSource Failure Flow', () {
      testWidgets('Shows error when release database operation fails', (WidgetTester tester) async {
        when(() => mockLicenseRepository.fetchLicenseInfoById(licenseId: tLicenseId))
            .thenAnswer((_) async => Right(tLicenseEntity));
        when(() => mockDetainLicensesRepository.isLicenseDetained(licenseId: tLicenseId))
            .thenAnswer((_) async => const Right(true));
        when(() => mockDetainLicensesRepository.getDetainLicenseInfoByLicenseId(licenseId: tLicenseId))
            .thenAnswer((_) async => Right(tDetainLicense));
        when(() => mockLoginRepository.getStoredCredentials(key: any(named: 'key')))
            .thenAnswer((_) async => tLoginEntity);
        when(() => mockApplicationTypesRepository.getApplicationTypeInfoByID(
              applicationType: any(named: 'applicationType'),
            ))
            .thenAnswer((_) async => Right(tApplicationTypeEntity));
        when(() => mockUserRepository.getUserInfoByUserID(userID: tUserId))
            .thenAnswer((_) async => Right(tUserEntity));
        when(() => mockLicenseRepository.fetchLicenseDetailsInfoById(licenseId: tLicenseId))
            .thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(() => mockReleaseDetainedLicenseRepository.releaseDetainedLicense(params: any(named: 'params')))
            .thenAnswer((_) async => Left(const LocalDatabaseFailure('Database release failed')));

        await pumpScreen(tester);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
        await tester.pumpAndSettle();

        final releaseButton = find.widgetWithText(AppButton, 'Release');
        await tester.ensureVisible(releaseButton);
        await tester.tap(releaseButton);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Confirm Release License'));
        await tester.pumpAndSettle();

        expect(find.byType(mui.AlertDialog), findsOneWidget);
        expect(find.text('Error'), findsOneWidget);
        expect(find.text('Database release failed'), findsOneWidget);
      });
    });
  });
}
