import 'package:dartz/dartz.dart';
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
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_driving_license_application_info_use_case.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_use_cases/get_data_shared_pref_use_case.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/tests/take_test/domain/use_case/get_take_test_info_use_case.dart';
import 'package:dvld/features/tests/take_test/ui/logic/take_test_cubit/take_test_cubit.dart';
import 'package:dvld/features/tests/take_test/ui/screens/take_test_screen.dart';
import 'package:dvld/features/tests/test_appointments/domain/entities/test_appointment_entity.dart';
import 'package:dvld/features/tests/test_appointments/domain/repositories/test_appointments_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_entity.dart';
import 'package:dvld/features/tests/tests_core/domain/entities/test_result_status.dart';
import 'package:dvld/features/tests/tests_core/domain/repositories/test_repository.dart';
import 'package:dvld/features/tests/tests_core/domain/use_cases/add_new_test_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockTestAppointmentsRepository extends Mock
    implements TestAppointmentsRepository {}

class MockTestRepository extends Mock implements TestRepository {}

class MockGetDrivingLicenseApplicationInfoUseCase extends Mock
    implements GetDrivingLicenseApplicationInfoUseCase {}

class MockGetDataSharedPrefUseCase extends Mock
    implements GetDataSharedPrefUseCase {}

class MockAddNewTestUseCase extends Mock implements AddNewTestUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockTestAppointmentsRepository mockTestAppointmentsRepo;
  late MockTestRepository mockTestRepo;
  late MockGetDrivingLicenseApplicationInfoUseCase mockGetDrivingLicenseAppInfo;
  late MockGetDataSharedPrefUseCase mockGetDataSharedPref;
  late MockAddNewTestUseCase mockAddNewTest;
  late GoRouter testRouter;

  const tTestAppointmentId = 1;
  const tLocalAppId = 10;

  final tTestAppointment = TestAppointmentEntity(
    testAppointmentID: TestAppointmentId(tTestAppointmentId),
    appointmentDate: DateTime(2024, 6, 1),
    paidFees: 10.0,
    isLocked: false,
    testTypeID: TestTypeId(1),
    localDrLiApplicationID: LocalLicenseAppId(tLocalAppId),
    createdByUserID: UserId(1),
  );

  final tLocalAppDetails = LocalDrivingLicenseApplicationDetailsReadEntity(
    localApplicationEntity: const LocalDrivingLicenseApplicationEntity(
      applicationId: 1,
      licenseClassId: 1,
      localDrLiAppId: tLocalAppId,
    ),
    applicationEntity: ApplicationEntity(
      applicationId: 1,
      applicantPersonId: 1,
      applicationTypeId: 1,
      applicationDate: DateTime(2024, 1, 1),
      applicationStatus: ApplicationStatus.newApp,
      lastStatusDate: DateTime(2024, 1, 1),
      paidFees: 100,
      createdByUserId: 1,
    ),
    licenseClassEntity: const LicenseClassEntity(
      licenseClassId: 1,
      className: 'Class 3',
      classDescription: 'Ordinary',
      minimumAllowedAge: 18,
      defaultValidityLength: 10,
      classFees: 100,
    ),
    personEntity: PeopleEntity(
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
    ),
    applicationTypeEntity: const ApplicationTypeEntity(
      applicationTypeId: 1,
      applicationTypeTitle: 'New Local License',
      applicationTypeFees: 15,
    ),
    userEntity: const UserEntity(
      userID: 1,
      personID: 1,
      userName: 'admin',
      password: 'password',
      isActive: true,
    ),
    passedTestsCount: 0,
  );

  setUpAll(() {
    registerFallbackValue(
      TestEntity(
        testAppointmentId: tTestAppointmentId,
        testResult: TestResult.pass,
        createdByUserId: 1,
      ),
    );
  });

  setUp(() async {
    mockTestAppointmentsRepo = MockTestAppointmentsRepository();
    mockTestRepo = MockTestRepository();
    mockGetDrivingLicenseAppInfo =
        MockGetDrivingLicenseApplicationInfoUseCase();
    mockGetDataSharedPref = MockGetDataSharedPrefUseCase();
    mockAddNewTest = MockAddNewTestUseCase();

    await di.getIt.reset();
    di.getIt.registerSingleton<TestAppointmentsRepository>(
      mockTestAppointmentsRepo,
    );
    di.getIt.registerSingleton<TestRepository>(mockTestRepo);
    di.getIt.registerSingleton<GetDrivingLicenseApplicationInfoUseCase>(
      mockGetDrivingLicenseAppInfo,
    );
    di.getIt.registerSingleton<GetDataSharedPrefUseCase>(mockGetDataSharedPref);
    di.getIt.registerSingleton<AddNewTestUseCase>(mockAddNewTest);

    di.getIt.registerLazySingleton<GetTakeTestInfoUseCase>(
      () => GetTakeTestInfoUseCase(
        di.getIt<TestAppointmentsRepository>(),
        di.getIt<GetDrivingLicenseApplicationInfoUseCase>(),
        di.getIt<TestRepository>(),
      ),
    );

    di.getIt.registerFactory<TakeTestCubit>(
      () => TakeTestCubit(
        di.getIt<GetTakeTestInfoUseCase>(),
        di.getIt<AddNewTestUseCase>(),
        di.getIt<GetDataSharedPrefUseCase>(),
      ),
    );

    testRouter = GoRouter(
      initialLocation:
          '${DRoutes.takeTestScreen}?testAppointmentId=$tTestAppointmentId',
      routes: [
        GoRoute(
          path: DRoutes.takeTestScreen,
          name: DRoutes.takeTestScreen,
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  di.getIt<TakeTestCubit>()
                    ..loadTakeTestData(testAppointmentID: tTestAppointmentId),
              child: const TakeTestScreen(),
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

  void setupSuccessfulLoadStubs() {
    when(
      () => mockTestAppointmentsRepo.getTestAppointmentInfoByID(
        testAppointmentID: tTestAppointmentId,
      ),
    ).thenAnswer((_) async => Right(tTestAppointment));
    when(
      () => mockTestRepo.getTotalTrialsPerTest(
        localDLApplicationID: tTestAppointment.localDrLiApplicationID,
        testID: tTestAppointment.testTypeID,
      ),
    ).thenAnswer((_) async => const Right(1));
    when(
      () => mockGetDrivingLicenseAppInfo.call(
        tTestAppointment.localDrLiApplicationID,
      ),
    ).thenAnswer((_) async => Right(tLocalAppDetails));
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
  }

  group('TakeTestScreen - Feature Integration Tests', () {
    testWidgets(
      'Happy Path - Loads take test info and renders form successfully',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs();

        await pumpScreen(tester);

        expect(find.byType(TakeTestScreen), findsOneWidget);
        expect(find.text('Take Test'), findsOneWidget);
        expect(find.text('John M Doe'), findsOneWidget);
        expect(find.text('Class 3'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget);
      },
    );

    testWidgets(
      'Happy Path - Saves test result successfully when Save is tapped and confirmed',
      (WidgetTester tester) async {
        setupSuccessfulLoadStubs();
        when(
          () => mockAddNewTest.call(any()),
        ).thenAnswer((_) async => const Right(123));

        await pumpScreen(tester);

        expect(find.text('Save'), findsOneWidget);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Confirm Save'), findsOneWidget);
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        expect(find.text('Success'), findsOneWidget);
        expect(find.text('Test saved successfully'), findsOneWidget);
      },
    );

    testWidgets(
      'DataSource Failure Flow - Displays error message when loading test info fails',
      (WidgetTester tester) async {
        when(
          () => mockTestAppointmentsRepo.getTestAppointmentInfoByID(
            testAppointmentID: tTestAppointmentId,
          ),
        ).thenAnswer(
          (_) async =>
              const Left(LocalDatabaseFailure('Failed to load appointment')),
        );

        await pumpScreen(tester);

        expect(find.byType(TakeTestScreen), findsOneWidget);
        expect(find.text('Failed to load test information'), findsOneWidget);
      },
    );
  });
}
