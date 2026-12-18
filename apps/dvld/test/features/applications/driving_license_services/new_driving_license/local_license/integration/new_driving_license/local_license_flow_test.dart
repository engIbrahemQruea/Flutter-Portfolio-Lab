import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/application_types/domain/use_cases/get_application_types_info_by_id_use_case.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_active_application_id_for_license_class_use_case.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_application_info_by_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/create_local_driving_license_application_and_applications_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_all_license_classes_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_local_driving_license_application_info_by_id_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/is_license_exist_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/update_local_driving_license_application_and_applications_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/add_update_local_driving_license_application_screen.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_repository/login_repository.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_national_no_use_case.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:mocktail/mocktail.dart';

class MockLocalDrivingLicenseApplicationRepository extends Mock
    implements LocalDrivingLicenseApplicationRepository {}

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

class MockApplicationTypesRepository extends Mock
    implements ApplicationTypesRepository {}

class MockLoginRepository extends Mock implements LoginRepository {}

class MockPeopleRepos extends Mock implements PeopleRepos {}

class MockUserRepository extends Mock implements UserRepository {}

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLocalDrivingLicenseApplicationRepository mockLocalRepo;
  late MockApplicationsRepository mockAppsRepo;
  late MockApplicationTypesRepository mockAppTypesRepo;
  late MockLoginRepository mockLoginRepo;
  late MockPeopleRepos mockPeopleRepos;
  late MockUserRepository mockUserRepo;
  late MockLicenseRepository mockLicenseRepo;
  late GoRouter testRouter;

  final tLoginEntity = const LoginEntity(
    userId: 42,
    personId: 100,
    userName: 'test_user',
    password: 'password',
    isActive: true,
  );

  final tApplicationEntity = ApplicationEntity(
    applicationId: 1,
    applicantPersonId: 100,
    applicationDate: DateTime(2024, 1, 1),
    applicationTypeId: 1,
    applicationStatus: ApplicationStatus.newApp,
    lastStatusDate: DateTime(2024, 1, 1),
    paidFees: 15.0,
    createdByUserId: 42,
  );

  final tLicenseClasses = [
    const LicenseClassEntity(
      licenseClassId: 3,
      className: 'Class 3',
      classDescription: 'Ordinary driving license',
      minimumAllowedAge: 18,
      defaultValidityLength: 10,
      classFees: 20.0,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(tLoginEntity);
    registerFallbackValue(tApplicationEntity);
  });

  setUp(() async {
    mockLocalRepo = MockLocalDrivingLicenseApplicationRepository();
    mockAppsRepo = MockApplicationsRepository();
    mockAppTypesRepo = MockApplicationTypesRepository();
    mockLoginRepo = MockLoginRepository();
    mockPeopleRepos = MockPeopleRepos();
    mockUserRepo = MockUserRepository();
    mockLicenseRepo = MockLicenseRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    di.getIt.registerSingleton<LocalDrivingLicenseApplicationRepository>(mockLocalRepo);
    di.getIt.registerSingleton<ApplicationsRepository>(mockAppsRepo);
    di.getIt.registerSingleton<ApplicationTypesRepository>(mockAppTypesRepo);
    di.getIt.registerSingleton<LoginRepository>(mockLoginRepo);
    di.getIt.registerSingleton<PeopleRepos>(mockPeopleRepos);
    di.getIt.registerSingleton<UserRepository>(mockUserRepo);
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepo);

    di.getIt.registerLazySingleton<GetDataSharedPrefUseCase>(
      () => GetDataSharedPrefUseCase(di.getIt<LoginRepository>()),
    );
    di.getIt.registerLazySingleton<GetApplicationInfoByIDUseCase>(
      () => GetApplicationInfoByIDUseCase(di.getIt<ApplicationsRepository>()),
    );
    di.getIt.registerLazySingleton<GetApplicationTypesInfoByIDUseCase>(
      () => GetApplicationTypesInfoByIDUseCase(di.getIt<ApplicationTypesRepository>()),
    );
    di.getIt.registerLazySingleton<GetAllLicenseClassesUseCase>(
      () => GetAllLicenseClassesUseCase(di.getIt<LocalDrivingLicenseApplicationRepository>()),
    );
    di.getIt.registerLazySingleton<GetActiveApplicationIDForLicenseClassUseCase>(
      () => GetActiveApplicationIDForLicenseClassUseCase(di.getIt<ApplicationsRepository>()),
    );
    di.getIt.registerLazySingleton<CreateLocalDrivingLicenseApplicationAndApplicationsUseCase>(
      () => CreateLocalDrivingLicenseApplicationAndApplicationsUseCase(di.getIt<LocalDrivingLicenseApplicationRepository>()),
    );
    di.getIt.registerLazySingleton<GetLocalDrivingLicenseApplicationInfoByIdUseCase>(
      () => GetLocalDrivingLicenseApplicationInfoByIdUseCase(
        di.getIt<LocalDrivingLicenseApplicationRepository>(),
        di.getIt<ApplicationsRepository>(),
        di.getIt<UserRepository>(),
      ),
    );
    di.getIt.registerLazySingleton<UpdateLocalDrivingLicenseApplicationAndApplicationsUseCase>(
      () => UpdateLocalDrivingLicenseApplicationAndApplicationsUseCase(di.getIt<LocalDrivingLicenseApplicationRepository>()),
    );
    di.getIt.registerLazySingleton<IsLicenseExistUseCase>(
      () => IsLicenseExistUseCase(
        di.getIt<LocalDrivingLicenseApplicationRepository>(),
        di.getIt<LicenseRepository>(),
        di.getIt<GetApplicationInfoByIDUseCase>(),
      ),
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

    di.getIt.registerFactory<AddUpdateLocalDrLiApplicationScreenCubit>(
      () => AddUpdateLocalDrLiApplicationScreenCubit(
        di.getIt(),
        di.getIt(),
        di.getIt(),
        di.getIt(),
        di.getIt(),
        di.getIt(),
        di.getIt(),
        di.getIt(),
      ),
    );

    di.getIt.registerFactory<PersonSelectorCubit>(
      () => PersonSelectorCubit(
        di.getIt(),
        di.getIt(),
        di.getIt(),
      ),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.addUpdateLocalDrLiApplicationsScreen,
      routes: [
        GoRoute(
          path: DRoutes.addUpdateLocalDrLiApplicationsScreen,
          name: DRoutes.addUpdateLocalDrLiApplicationsScreen,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => di.getIt<PersonSelectorCubit>(),
              ),
              BlocProvider(
                create: (context) => di.getIt<AddUpdateLocalDrLiApplicationScreenCubit>()
                  ..initAddUpdateLocalDrLiApplicationScreen(localDrLiApplicationID: null),
              ),
            ],
            child: const AddUpdateLocalDrivingLicenseApplicationScreen(),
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

  group('Local Driving License Feature - End-to-End Flow Tests', () {
    testWidgets('Initial loading of license classes and application fees', (WidgetTester tester) async {
      when(() => mockAppsRepo.getApplicationInfoByID(applicationId: any(named: 'applicationId')))
          .thenAnswer((_) async => Right(tApplicationEntity));
      when(() => mockLoginRepo.getStoredCredentials(key: any(named: 'key')))
          .thenAnswer((_) async => tLoginEntity);
      when(() => mockLocalRepo.getAllLicenseClasses())
          .thenAnswer((_) async => Right(tLicenseClasses));
      when(() => mockAppTypesRepo.getApplicationTypeInfoByID(applicationType: any(named: 'applicationType')))
          .thenAnswer((_) async => Right(ApplicationTypeEntity(
                applicationTypeId: 1,
                applicationTypeTitle: 'New Local',
                applicationTypeFees: 15.0,
              )));

      await pumpScreen(tester);

      expect(find.byType(AddUpdateLocalDrivingLicenseApplicationScreen), findsOneWidget);
      expect(find.text('Add Local Driving License Application'), findsWidgets);
    });
  });
}
