import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/domain/value_objects/app_ids.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/application_types/domain/repositories/application_types_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/read_entity/local_driving_license_application_details_read_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_driving_license_application_info_use_case.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/schedule_test/domain/use_case/get_schedule_test_info_use_case.dart';
import 'package:dvld/features/tests/schedule_test/domain/use_case/save_schedule_test_info_use_case.dart';
import 'package:dvld/features/tests/schedule_test/ui/logic/schedule_test/schedule_test_cubit.dart';
import 'package:dvld/features/tests/schedule_test/ui/screens/schedule_test_widget_screen.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/create_schedule_and_retake_test_application_use_case.dart';
import 'package:dvld/features/tests/test_appointments/domain/use_cases/index_test_appointment_use_case.dart';
import 'package:dvld/features/tests/test_types/domain/entities/test_type_entity.dart';
import 'package:dvld/features/tests/test_types/domain/repositories/test_types_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDrivingLicenseApplicationInfoUseCase extends Mock
    implements GetDrivingLicenseApplicationInfoUseCase {}

class MockTestRepository extends Mock implements TestRepository {}

class MockTestAppointmentsRepository extends Mock
    implements TestAppointmentsRepository {}

class MockTestTypesRepository extends Mock implements TestTypesRepository {}

class MockApplicationTypesRepository extends Mock
    implements ApplicationTypesRepository {}

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

class MockCreateScheduleAndRetakeTestApplicationUseCase extends Mock
    implements CreateScheduleAndRetakeTestApplicationUseCase {}

class MockUpdateTestAppointmentUseCase extends Mock
    implements UpdateTestAppointmentUseCase {}

class MockAddTestAppointmentUseCase extends Mock
    implements AddTestAppointmentUseCase {}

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
  LoginEntity get loginEntity => const LoginEntity(
    userId: 1,
    personId: 1,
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

  late MockGetDrivingLicenseApplicationInfoUseCase mockGetDrivingLicenseAppInfo;
  late MockTestRepository mockTestRepo;
  late MockTestAppointmentsRepository mockTestAppointmentsRepo;
  late MockTestTypesRepository mockTestTypesRepo;
  late MockApplicationTypesRepository mockApplicationTypesRepo;
  late MockGetDataSharedPrefUseCase mockGetDataSharedPref;
  late MockCreateScheduleAndRetakeTestApplicationUseCase
  mockCreateScheduleUseCase;
  late MockUpdateTestAppointmentUseCase mockUpdateAppointmentUseCase;
  late MockAddTestAppointmentUseCase mockAddAppointmentUseCase;
  late GoRouter testRouter;

  const tLocalAppId = 10;
  const tTestType = ScheduleTestType.vision;

  final dummyLocalAppDetails =
      MockLocalDrivingLicenseApplicationDetailsReadEntity();

  setUpAll(() {
    registerFallbackValue(
      const LoadScheduleTestInfoParams(
        localDriLiceApplicationId: tLocalAppId,
        testType: tTestType,
      ),
    );
    registerFallbackValue(ScheduleTestType.vision);
    registerFallbackValue(ScheduleMode.addNew);
    registerFallbackValue(ScheduleTestCreationMode.firstTime);
    registerFallbackValue(
      TestAppointmentEntity(
        appointmentDate: DateTime(2024, 6, 1),
        paidFees: 10.0,
        isLocked: false,
        testTypeID: TestTypeId(1),
        localDrLiApplicationID: LocalLicenseAppId(10),
        createdByUserID: UserId(1),
      ),
    );
  });

  setUp(() async {
    mockGetDrivingLicenseAppInfo =
        MockGetDrivingLicenseApplicationInfoUseCase();
    mockTestRepo = MockTestRepository();
    mockTestAppointmentsRepo = MockTestAppointmentsRepository();
    mockTestTypesRepo = MockTestTypesRepository();
    mockApplicationTypesRepo = MockApplicationTypesRepository();
    mockGetDataSharedPref = MockGetDataSharedPrefUseCase();
    mockCreateScheduleUseCase =
        MockCreateScheduleAndRetakeTestApplicationUseCase();
    mockUpdateAppointmentUseCase = MockUpdateTestAppointmentUseCase();
    mockAddAppointmentUseCase = MockAddTestAppointmentUseCase();

    await di.getIt.reset();
    di.getIt.registerSingleton<GetDrivingLicenseApplicationInfoUseCase>(
      mockGetDrivingLicenseAppInfo,
    );
    di.getIt.registerSingleton<TestRepository>(mockTestRepo);
    di.getIt.registerSingleton<TestAppointmentsRepository>(
      mockTestAppointmentsRepo,
    );
    di.getIt.registerSingleton<TestTypesRepository>(mockTestTypesRepo);
    di.getIt.registerSingleton<ApplicationTypesRepository>(
      mockApplicationTypesRepo,
    );
    di.getIt.registerSingleton<GetDataSharedPrefUseCase>(mockGetDataSharedPref);
    di.getIt.registerSingleton<CreateScheduleAndRetakeTestApplicationUseCase>(
      mockCreateScheduleUseCase,
    );
    di.getIt.registerSingleton<UpdateTestAppointmentUseCase>(
      mockUpdateAppointmentUseCase,
    );
    di.getIt.registerSingleton<AddTestAppointmentUseCase>(
      mockAddAppointmentUseCase,
    );

    di.getIt.registerLazySingleton<GetScheduleTestInfoUseCase>(
      () => GetScheduleTestInfoUseCase(
        di.getIt<GetDrivingLicenseApplicationInfoUseCase>(),
        di.getIt<TestRepository>(),
        di.getIt<TestAppointmentsRepository>(),
        di.getIt<TestTypesRepository>(),
        di.getIt<ApplicationTypesRepository>(),
        di.getIt<GetDataSharedPrefUseCase>(),
      ),
    );

    di.getIt.registerLazySingleton<SaveScheduleTestAppointmentUseCase>(
      () => SaveScheduleTestAppointmentUseCase(
        di.getIt<CreateScheduleAndRetakeTestApplicationUseCase>(),
        di.getIt<UpdateTestAppointmentUseCase>(),
        di.getIt<AddTestAppointmentUseCase>(),
      ),
    );

    di.getIt.registerFactory<ScheduleTestCubit>(
      () => ScheduleTestCubit(
        di.getIt<GetScheduleTestInfoUseCase>(),
        di.getIt<SaveScheduleTestAppointmentUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation:
          '${DRoutes.scheduleTestWidgetScreen}?localDrLiApplicationId=$tLocalAppId',
      routes: [
        GoRoute(
          path: DRoutes.scheduleTestWidgetScreen,
          name: DRoutes.scheduleTestWidgetScreen,
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  di.getIt<ScheduleTestCubit>()
                    ..loadData(localAppId: tLocalAppId, testType: tTestType),
              child: const ScheduleTestWidgetScreen(),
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

  void setupSuccessfulLoadStubs({bool hasActiveAppointment = false}) {
    when(
      () => mockGetDrivingLicenseAppInfo.call(tLocalAppId),
    ).thenAnswer((_) async => Right(dummyLocalAppDetails));
    when(
      () => mockGetDataSharedPref.call(stringKey: any(named: 'stringKey')),
    ).thenAnswer(
      (_) async => const LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'admin',
        password: 'password',
        isActive: true,
      ),
    );
    when(
      () => mockTestRepo.doesAttendTestType(
        localDLApplicationID: tLocalAppId,
        testTypeID: tTestType.value,
      ),
    ).thenAnswer((_) async => const Right(false));
    when(
      () => mockTestRepo.getTotalTrialsPerTest(
        testID: tTestType.value,
        localDLApplicationID: tLocalAppId,
      ),
    ).thenAnswer((_) async => const Right(0));
    when(
      () => mockTestTypesRepo.getTestTypeInfoByID(testType: tTestType.value),
    ).thenAnswer(
      (_) async => Right(
        TestTypeEntity(
          testTypeId: tTestType.value,
          testTypeTitle: 'Vision Test',
          testTypeDescription: 'Vision test description',
          testTypeFees: 10.0,
        ),
      ),
    );
    when(
      () => mockTestAppointmentsRepo.isThereAnActiveScheduledTest(
        localDLApplicationID: tLocalAppId,
        testTypeID: tTestType.value,
      ),
    ).thenAnswer((_) async => Right(hasActiveAppointment));
    when(
      () => mockApplicationTypesRepo.getApplicationTypeInfoByID(
        applicationType: any(named: 'applicationType'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        ApplicationTypeEntity(
          applicationTypeId: 1,
          applicationTypeTitle: 'Retake Test',
          applicationTypeFees: 5.0,
        ),
      ),
    );
  }

  group('ScheduleTestWidgetScreen - Feature Integration Tests', () {
    testWidgets(
      'Happy Path - Loads schedule test info and renders form successfully',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs();

        await pumpScreen(tester);

        expect(find.byType(ScheduleTestWidgetScreen), findsOneWidget);
        expect(find.text('Schedule Test'), findsOneWidget);
        expect(find.text('10'), findsOneWidget); // D.L.App ID
        expect(find.text('Class 3'), findsOneWidget);
        expect(find.text('John M Doe'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget);
      },
    );

    testWidgets(
      'Happy Path - Saves appointment successfully when Save is tapped',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs();
        when(
          () => mockAddAppointmentUseCase.call(any()),
        ).thenAnswer((_) async => const Right(123));

        await pumpScreen(tester);

        expect(find.text('Save'), findsOneWidget);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Data Saved Successfully.'), findsAtLeast(1));
      },
    );

    testWidgets(
      'Business Rule Flow - Displays blocking constraint warning when active appointment exists',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs(hasActiveAppointment: true);

        await pumpScreen(tester);

        expect(find.byType(ScheduleTestWidgetScreen), findsOneWidget);
        expect(
          find.text('Person Already has an active appointment for this test'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DataSource Failure Flow - Displays error message when loading info fails',
      (WidgetTester tester) async {
        when(() => mockGetDrivingLicenseAppInfo.call(tLocalAppId)).thenAnswer(
          (_) async => const Left(LocalDatabaseFailure('Database error')),
        );

        await pumpScreen(tester);

        expect(find.byType(ScheduleTestWidgetScreen), findsOneWidget);
        expect(find.text('Database error'), findsOneWidget);
      },
    );
  });
}
