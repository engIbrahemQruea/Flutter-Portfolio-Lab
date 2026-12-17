import 'package:dartz/dartz.dart';
import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_driving_license_application_info_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/logic/driving_license_application_info_cubit/driving_license_application_info_cubit.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/test_appointments/data/data_sources/test_appointment_local_data_source.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/test_appointments/ui/logic/test_appointments_list/test_appointments_list_cubit.dart';
import 'package:dvld/features/tests/test_appointments/ui/screens/test_appointments_list_screen.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/get_last_test_by_person_id_and_test_type_id_and_license_class_id_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class MockAppDatabase extends Mock implements AppDatabase {}

class MockTestAppointmentsRepository extends Mock
    implements TestAppointmentsRepository {}

class MockTestAppointmentLocalDataSource extends Mock
    implements TestAppointmentLocalDataSource {}

class MockGetDrivingLicenseApplicationInfoUseCase extends Mock
    implements GetDrivingLicenseApplicationInfoUseCase {}

class MockLocalDrivingLicenseApplicationRepository extends Mock
    implements LocalDrivingLicenseApplicationRepository {}

class MockGetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase
    extends Mock
    implements GetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase {}

class MockLocalDrivingLicenseApplicationDetailsReadEntity extends Fake
    implements LocalDrivingLicenseApplicationDetailsReadEntity {
  @override
  LocalDrivingLicenseApplicationEntity get localApplicationEntity =>
      const LocalDrivingLicenseApplicationEntity(
        applicationId: 1,
        licenseClassId: 1,
        localDrLiAppId: 10,
      );

  @override
  ApplicationEntity get applicationEntity => ApplicationEntity(
    applicationId: 1,
    applicantPersonId: 1,
    applicationTypeId: 1,
    applicationDate: DateTime(2024, 1, 1),
    applicationStatus: ApplicationStatus.newApp,
    lastStatusDate: DateTime(2024, 1, 1),
    paidFees: 100,
    createdByUserId: 1,
  );

  @override
  LicenseClassEntity get licenseClassEntity => const LicenseClassEntity(
    licenseClassId: 1,
    className: 'Class 3',
    classDescription: 'Ordinary Driving License',
    minimumAllowedAge: 18,
    defaultValidityLength: 10,
    classFees: 100,
  );

  @override
  PeopleEntity get personEntity => PeopleEntity(
    personId: 1,
    nationalNo: '123456789',
    firstName: 'John',
    secondName: 'M',
    lastName: 'Doe',
    dateOfBirth: '1990-01-01',
    gender: 1,
    address: 'Amman',
    phone: '555-1234',
    nationalityCountryId: 1,
  );

  @override
  ApplicationTypeEntity get applicationTypeEntity =>
      const ApplicationTypeEntity(
        applicationTypeId: 1,
        applicationTypeTitle: 'New Local License',
        applicationTypeFees: 15,
      );

  @override
  UserEntity get userEntity => const UserEntity(
    userID: 1,
    personID: 1,
    userName: 'admin',
    password: 'password',
    isActive: true,
  );

  @override
  int get passedTestsCount => 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockTestAppointmentsRepository mockTestAppointmentsRepo;
  late MockGetDrivingLicenseApplicationInfoUseCase mockGetDrivingLicenseAppInfo;
  late MockLocalDrivingLicenseApplicationRepository
  mockLocalDrivingLicenseApplicationRepository;
  late MockGetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase
  mockGetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase;
  late GoRouter testRouter;

  const tLocalAppId = 10;
  const tTestType = ScheduleTestType.vision;

  final tLocalAppDetails =
      MockLocalDrivingLicenseApplicationDetailsReadEntity();

  final tAppointmentItem = TestAppointmentEntity(
    testAppointmentID: TestAppointmentId(1),
    appointmentDate: DateTime(2024, 6, 1),
    paidFees: 10.0,
    isLocked: false,
    testTypeID: TestTypeId(tTestType.value),
    localDrLiApplicationID: LocalLicenseAppId(tLocalAppId),
    createdByUserID: UserId(1),
  );

  setUp(() async {
    mockTestAppointmentsRepo = MockTestAppointmentsRepository();
    mockGetDrivingLicenseAppInfo =
        MockGetDrivingLicenseApplicationInfoUseCase();
    mockLocalDrivingLicenseApplicationRepository =
        MockLocalDrivingLicenseApplicationRepository();
    mockGetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase =
        MockGetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase();

    await di.getIt.reset();
    di.getIt.allowReassignment = true;

    di.getIt.registerSingleton<AppDatabase>(MockAppDatabase());

    // Call registerTestAppointmentsDependencies first so all real lazy
    // singletons are registered (including TestAppointmentLocalDataSourceImpl).
    di.registerTestAppointmentsDependencies();

    // Override the real data source with a mock so tests stay offline.
    di.getIt.registerSingleton<TestAppointmentLocalDataSource>(
      MockTestAppointmentLocalDataSource(),
    );
    di.getIt.registerSingleton<TestAppointmentsRepository>(
      mockTestAppointmentsRepo,
    );
    di.getIt.registerSingleton<GetDrivingLicenseApplicationInfoUseCase>(
      mockGetDrivingLicenseAppInfo,
    );
    di.getIt.registerSingleton<LocalDrivingLicenseApplicationRepository>(
      mockLocalDrivingLicenseApplicationRepository,
    );
    di.getIt.registerSingleton<
      GetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase
    >(mockGetLastTestByPersonIDAndTestTypeIDAndLicenseClassIDUseCase);

    di.getIt.registerFactory<DrivingLicenseApplicationInfoCubit>(
      () => DrivingLicenseApplicationInfoCubit(
        di.getIt<GetDrivingLicenseApplicationInfoUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation:
          '${DRoutes.listTestAppointmentsScreen}?localDrLiApplicationId=$tLocalAppId',
      routes: [
        GoRoute(
          path: DRoutes.listTestAppointmentsScreen,
          name: DRoutes.listTestAppointmentsScreen,
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) =>
                      di.getIt<DrivingLicenseApplicationInfoCubit>()
                        ..loadApplicationInfoByLocalDrivingLicenseAppID(
                          localDriLiceApplicationId: tLocalAppId,
                        ),
                ),
                BlocProvider(
                  create: (context) => di.getIt<TestAppointmentsListCubit>()
                    ..getTestAppointmentsPerTestType(
                      localDLapplicationID: tLocalAppId,
                      testTypeID: tTestType.value,
                    ),
                ),
              ],
              child: TestAppointmentsListScreen(testType: tTestType),
            );
          },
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

  void setupSuccessfulLoadStubs({List<TestAppointmentEntity>? items}) {
    when(
      () => mockGetDrivingLicenseAppInfo.call(tLocalAppId),
    ).thenAnswer((_) async => Right(tLocalAppDetails));
    when(
      () => mockTestAppointmentsRepo.getApplicationTestAppointmentsPerTestType(
        localDLApplicationID: tLocalAppId,
        testTypeID: tTestType.value,
      ),
    ).thenAnswer((_) async => Right(items ?? [tAppointmentItem]));
  }

  group('TestAppointmentsListScreen - Feature Integration Tests', () {
    testWidgets(
      'Happy Path - Loads appointments and renders SfDataGrid successfully',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs();

        await pumpScreen(tester);

        expect(find.byType(TestAppointmentsListScreen), findsOneWidget);
        expect(find.text('Vision Test Appointments'), findsOneWidget);
        expect(find.byType(SfDataGrid), findsOneWidget);
        expect(find.text('Total Records: 1'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);
        expect(find.text('10.0'), findsOneWidget);
        expect(find.text('Unlocked'), findsOneWidget);
      },
    );

    testWidgets(
      'Empty State - Displays no test appointments message when list is empty',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs(items: []);

        await pumpScreen(tester);

        expect(find.byType(TestAppointmentsListScreen), findsOneWidget);
        expect(
          find.text('No test appointments for this application'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DataSource Failure Flow - Displays error message when loading appointments fails',
      (WidgetTester tester) async {
        when(
          () => mockGetDrivingLicenseAppInfo.call(tLocalAppId),
        ).thenAnswer((_) async => Right(tLocalAppDetails));
        when(
          () => mockTestAppointmentsRepo
              .getApplicationTestAppointmentsPerTestType(
                localDLApplicationID: tLocalAppId,
                testTypeID: tTestType.value,
              ),
        ).thenAnswer(
          (_) async => const Left<Failure, List<TestAppointmentEntity>>(
            LocalDatabaseFailure('Failed to load appointments'),
          ),
        );

        await pumpScreen(tester);

        expect(find.byType(TestAppointmentsListScreen), findsOneWidget);
        expect(find.text('Failed to load appointments'), findsOneWidget);
      },
    );
  });
}
