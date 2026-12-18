import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/new_international_license_read_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_active_international_license_id_by_driver_id_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_init_details_new_international_license_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/issue_international_license_use_case.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/new_international_license_screen/logic/new_international_license_cubit/new_international_license_cubit.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/new_international_license_screen/new_international_license_screen.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_info_by_license_id_use_case.dart';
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

class MockInternationalLicenseRepository extends Mock
    implements InternationalLicenseRepository {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockLoginRepository extends Mock implements LoginRepository {}

class MockDetainLicensesRepository extends Mock
    implements DetainLicensesRepository {}

class MockApplicationTypesRepository extends Mock
    implements ApplicationTypesRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockInternationalLicenseRepository mockInterRepo;
  late MockLicenseRepository mockLicenseRepo;
  late MockLoginRepository mockLoginRepo;
  late MockDetainLicensesRepository mockDetainRepo;
  late MockApplicationTypesRepository mockAppTypesRepo;
  late GoRouter testRouter;

  const tLicenseId = 123;
  const tInternationalLicenseId = 789;

  final tLoginEntity = const LoginEntity(
    userId: 42,
    personId: 100,
    userName: 'test_user',
    password: 'password',
    isActive: true,
  );

  final tReadEntity = NewInternationalLicenseReadEntity(
    loginEntity: tLoginEntity,
    applicationTypeEntity: const ApplicationTypeEntity(
      applicationTypeId: 6,
      applicationTypeTitle: 'New International License',
      applicationTypeFees: 51.0,
    ),
    applicationDate: DateTime(2024, 1, 1),
    issueDate: DateTime(2024, 1, 1),
    expirationDate: DateTime(2025, 1, 1),
  );

  final tLicenseEntity = LicenseEntity(
    licenseID: tLicenseId,
    applicationId: 10,
    driverId: 100,
    licenseClass: 3, // Class 3 required for international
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
    registerFallbackValue(tLicenseEntity);
    registerFallbackValue(tReadEntity);
    registerFallbackValue((interLocalLicenseID: 0, iLApplicationID: 0));
    registerFallbackValue((licenseID: 0, createdUserID: 0));
    registerFallbackValue(0);
  });

  setUp(() async {
    mockInterRepo = MockInternationalLicenseRepository();
    mockLicenseRepo = MockLicenseRepository();
    mockLoginRepo = MockLoginRepository();
    mockDetainRepo = MockDetainLicensesRepository();
    mockAppTypesRepo = MockApplicationTypesRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    di.getIt.registerSingleton<InternationalLicenseRepository>(mockInterRepo);
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepo);
    di.getIt.registerSingleton<LoginRepository>(mockLoginRepo);
    di.getIt.registerSingleton<DetainLicensesRepository>(mockDetainRepo);
    di.getIt.registerSingleton<ApplicationTypesRepository>(mockAppTypesRepo);

    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );
    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );
    di.getIt.registerLazySingleton<GetApplicationTypesInfoByIDUseCase>(
      () => GetApplicationTypesInfoByIDUseCase(
        di.getIt<ApplicationTypesRepository>(),
      ),
    );
    di.getIt
        .registerLazySingleton<GetInitDetailsNewInternationalLicenseUseCase>(
          () => GetInitDetailsNewInternationalLicenseUseCase(
            di.getIt<GetDataSharedPrefUseCase>(),
            di.getIt<GetApplicationTypesInfoByIDUseCase>(),
          ),
        );
    di.getIt.registerLazySingleton<
      GetActiveInternationalLicenseIdByDriverIdUseCase
    >(
      () => GetActiveInternationalLicenseIdByDriverIdUseCase(
        di.getIt<InternationalLicenseRepository>(),
      ),
    );
    di.getIt.registerLazySingleton<FetchLicenseInfoByLicenseIdUseCase>(
      () => FetchLicenseInfoByLicenseIdUseCase(di.getIt<LicenseRepository>()),
    );
    di.getIt.registerLazySingleton<IssueInternationalLicenseUseCase>(
      () => IssueInternationalLicenseUseCase(
        di.getIt<InternationalLicenseRepository>(),
      ),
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
    di.getIt.registerFactory<NewInternationalLicenseCubit>(
      () => NewInternationalLicenseCubit(
        di.getIt<GetInitDetailsNewInternationalLicenseUseCase>(),
        di.getIt<GetActiveInternationalLicenseIdByDriverIdUseCase>(),
        di.getIt<FetchLicenseInfoByLicenseIdUseCase>(),
        di.getIt<IssueInternationalLicenseUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.newInternationalLicenseScreen,
      routes: [
        GoRoute(
          path: DRoutes.newInternationalLicenseScreen,
          name: DRoutes.newInternationalLicenseScreen,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    di.getIt<DriverLicenseInfoWithFilterCubit>(),
              ),
              BlocProvider(
                create: (context) =>
                    di.getIt<NewInternationalLicenseCubit>()..getInitDetails(),
              ),
            ],
            child: const NewInternationalLicenseScreen(),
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

  group('International License Feature - End-to-End Flow Tests', () {
    testWidgets(
      'Complete international license issue flow - search license, issue international license',
      (WidgetTester tester) async {
        when(
          () =>
              mockLoginRepo.getStoredCredentials(key: sharedPrefKeyCurrentUser),
        ).thenAnswer((_) async => tLoginEntity);
        when(
          () => mockAppTypesRepo.getApplicationTypeInfoByID(
            applicationType: any(named: 'applicationType'),
          ),
        ).thenAnswer((_) async => Right(tReadEntity.applicationTypeEntity));
        when(
          () => mockLicenseRepo.fetchLicenseInfoById(licenseId: tLicenseId),
        ).thenAnswer((_) async => Right(tLicenseEntity));
        when(
          () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
        ).thenAnswer((_) async => const Right(false));
        when(
          () => mockInterRepo.getActiveInternationalLicenseIDByDriverID(
            driverId: tLicenseEntity.driverId,
          ),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));
        when(
          () => mockInterRepo.issueInternationalLicense(
            param: any(named: 'param'),
          ),
        ).thenAnswer(
          (_) async => const Right((
            interLocalLicenseID: tInternationalLicenseId,
            iLApplicationID: 200,
          )),
        );

        await pumpScreen(tester);

        expect(find.byType(NewInternationalLicenseScreen), findsOneWidget);
        expect(find.text('New International License'), findsWidgets);

        final filterCubit = getFilterCubit(tester);
        await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
        await tester.pumpAndSettle();

        // Scroll to Issue button and tap
        await tester.drag(
          find.byType(mui.SingleChildScrollView).first,
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();

        final issueButton = find.widgetWithText(AppButton, 'Issue License');
        await tester.ensureVisible(issueButton);
        await tester.tap(issueButton);
        await tester.pumpAndSettle();

        expect(find.byType(mui.AlertDialog), findsOneWidget);
        expect(find.text('Confirm'), findsOneWidget);

        await tester.tap(find.text('Confirm Issue International License'));
        await tester.pumpAndSettle();

        verify(
          () => mockInterRepo.issueInternationalLicense(
            param: any(named: 'param'),
          ),
        ).called(1);
      },
    );

    testWidgets('Shows error when selected license class is not 3', (
      WidgetTester tester,
    ) async {
      final invalidLicense = tLicenseEntity.copyWith(licenseClass: 1);

      when(
        () => mockLoginRepo.getStoredCredentials(key: sharedPrefKeyCurrentUser),
      ).thenAnswer((_) async => tLoginEntity);
      when(
        () => mockAppTypesRepo.getApplicationTypeInfoByID(
          applicationType: any(named: 'applicationType'),
        ),
      ).thenAnswer((_) async => Right(tReadEntity.applicationTypeEntity));
      when(
        () => mockLicenseRepo.fetchLicenseInfoById(licenseId: tLicenseId),
      ).thenAnswer((_) async => Right(invalidLicense));
      when(
        () => mockDetainRepo.isLicenseDetained(licenseId: tLicenseId),
      ).thenAnswer((_) async => const Right(false));
      when(
        () =>
            mockLicenseRepo.fetchLicenseDetailsInfoById(licenseId: tLicenseId),
      ).thenAnswer((_) async => Right(tLicenseDetailsEntity));

      await pumpScreen(tester);

      final filterCubit = getFilterCubit(tester);
      await filterCubit.findLicenseDetailsInfoById(licenseId: tLicenseId);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Selected license must be Class 3'),
        findsWidgets,
      );
    });
  });
}
