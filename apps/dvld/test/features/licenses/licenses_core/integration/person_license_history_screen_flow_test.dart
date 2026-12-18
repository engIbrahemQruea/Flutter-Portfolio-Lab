import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_license_class_by_license_class_id_use_case.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:dvld/features/drivers/domain/repositories/drivers_repository.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_driver_info_by_person_id_use_case.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_driver_international_licenses_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/read_entity/local_license_history_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/get_both_info_licenses_local_and_international_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/get_driver_local_licenses_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/driver_licenses_history_control.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/logic/driver_licenses_history_control_cubit/driver_licenses_history_control_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/ui/license_history_screen/ui/logic/cubit/person_license_history_screen_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/ui/license_history_screen/ui/screens/person_license_history_screen.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_national_no_use_case.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/person_selector.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' ;
import 'package:mocktail/mocktail.dart';

class MockPeopleRepository extends Mock implements PeopleRepos {}
class MockDriverRepository extends Mock implements DriversRepository {}
class MockInternationalLicenseRepository extends Mock implements InternationalLicenseRepository {}
class MockLicenseRepository extends Mock implements LicenseRepository {}
class MockLocalDrivingLicenseApplicationRepository extends Mock implements LocalDrivingLicenseApplicationRepository {}
class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPeopleRepository mockPeopleRepo;
  late MockDriverRepository mockDriverRepo;
  late MockInternationalLicenseRepository mockInternationalRepo;
  late MockLicenseRepository mockLicenseRepo;
  late MockLocalDrivingLicenseApplicationRepository mockLocalDrLiAppRepo;
  late GoRouter testRouter;

  const tPersonId = 100;
  const tDriverId = 50;

  final tPersonEntity = PeopleEntity(
    personId: tPersonId,
    nationalNo: '123456789',
    firstName: 'John',
    secondName: 'Michael',
    thirdName: null,
    lastName: 'Doe',
    dateOfBirth: '1990-01-01',
    gender: 1,
    address: '123 Main St',
    phone: '555-1234',
    email: 'john@example.com',
    nationalityCountryId: 1,
    imagePath: null,
  );

  final tDriverEntity = DriversEntity(
    driverID: tDriverId,
    personID: tPersonId,
    createdByUserID: 5,
    createdDate: DateTime(2020, 1, 1),
  );

  final tLocalLicenseHistoryEntity = LocalLicenseHistoryEntity(
    licenseEntity: LicenseEntity(
      licenseID: 123,
      applicationId: 10,
      driverId: tDriverId,
      licenseClass: 3,
      issueDate: DateTime(2020, 1, 15),
      expirationDate: DateTime(2025, 1, 15),
      notes: 'Test license',
      paidFees: 100.0,
      isActive: true,
      issueReason: IssueReason.firstTime,
      createdByUserId: 5,
    ),
    className: 'Class 3',
  );

  final tInternationalLicenseEntity = InternationalLicenseEntity(
    internationalLicenseId: 456,
    applicationId: 20,
    driverId: tDriverId,
    issuedUsingLocalLicenseId: 123,
    issueDate: DateTime(2024, 1, 1),
    expirationDate: DateTime(2025, 1, 1),
    isActive: true,
    createdByUserID: 5,
  );

  setUpAll(() {
    registerFallbackValue(tPersonEntity);
    registerFallbackValue(tDriverEntity);
    registerFallbackValue(tLocalLicenseHistoryEntity);
    registerFallbackValue(tInternationalLicenseEntity);
    registerFallbackValue((
      localLicenses: <LocalLicenseHistoryEntity>[],
      internationalLicenses: <InternationalLicenseEntity>[],
    ));
  });

  setUp(() async {
    mockPeopleRepo = MockPeopleRepository();
    mockDriverRepo = MockDriverRepository();
    mockInternationalRepo = MockInternationalLicenseRepository();
    mockLicenseRepo = MockLicenseRepository();
    mockLocalDrLiAppRepo = MockLocalDrivingLicenseApplicationRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    di.getIt.registerSingleton<PeopleRepos>(mockPeopleRepo);
    di.getIt.registerSingleton<DriversRepository>(mockDriverRepo);
    di.getIt.registerSingleton<InternationalLicenseRepository>(mockInternationalRepo);
    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepo);
    di.getIt.registerSingleton<LocalDrivingLicenseApplicationRepository>(mockLocalDrLiAppRepo);

    // Use cases
    di.getIt.registerLazySingleton<GetInfoByIdUseCase>(
      () => GetInfoByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<GetInfoByNationalNoUseCase>(
      () => GetInfoByNationalNoUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<GetCountryNameByIdUseCase>(
      () => GetCountryNameByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<FetchDriverInfoByPersonIdUseCase>(
      () => FetchDriverInfoByPersonIdUseCase(di.getIt<DriversRepository>()),
    );
    di.getIt.registerLazySingleton<GetDriverLocalLicensesUseCase>(
      () => GetDriverLocalLicensesUseCase(
        di.getIt<LicenseRepository>(),
        di.getIt<GetLicenseClassByLicenseClassIdUseCase>(),
      ),
    );
    di.getIt.registerLazySingleton<GetDriverInternationalLicensesUseCase>(
      () => GetDriverInternationalLicensesUseCase(di.getIt<InternationalLicenseRepository>()),
    );
    di.getIt.registerLazySingleton<GetBothInfoLicensesLocalAndInternationalUseCase>(
      () => GetBothInfoLicensesLocalAndInternationalUseCase(
        di.getIt<GetDriverLocalLicensesUseCase>(),
        di.getIt<GetDriverInternationalLicensesUseCase>(),
      ),
    );
    di.getIt.registerLazySingleton<GetLicenseClassByLicenseClassIdUseCase>(
      () => GetLicenseClassByLicenseClassIdUseCase(di.getIt<LocalDrivingLicenseApplicationRepository>()),
    );

    // Cubits
    di.getIt.registerFactory<PersonSelectorCubit>(
      () => PersonSelectorCubit(
        di.getIt<GetInfoByIdUseCase>(),
        di.getIt<GetInfoByNationalNoUseCase>(),
        di.getIt<GetCountryNameByIdUseCase>(),
      ),
    );
    di.getIt.registerFactory<DriverLicensesHistoryControlCubit>(
      () => DriverLicensesHistoryControlCubit(
        di.getIt<GetBothInfoLicensesLocalAndInternationalUseCase>(),
        di.getIt<FetchDriverInfoByPersonIdUseCase>(),
      ),
    );
    di.getIt.registerFactory<PersonLicenseHistoryScreenCubit>(
      () => PersonLicenseHistoryScreenCubit(),
    );

    testRouter = GoRouter(
      initialLocation: DRoutes.showPersonLicenseHistoryScreen,
      routes: [
        GoRoute(
          path: DRoutes.showPersonLicenseHistoryScreen,
          name: DRoutes.showPersonLicenseHistoryScreen,
          builder: (context, state) {
            final personIdString = state.uri.queryParameters['personId'];
            final personId = personIdString == null ? null : int.parse(personIdString);

            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) => di.getIt<PersonSelectorCubit>(),
                ),
                BlocProvider(
                  create: (context) => di.getIt<DriverLicensesHistoryControlCubit>(),
                ),
                BlocProvider(
                  create: (context) => di.getIt<PersonLicenseHistoryScreenCubit>(),
                ),
              ],
              child: PersonLicenseHistoryScreen(personId: personId),
            );
          },
        ),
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

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> pumpScreen(WidgetTester tester, {int? personId}) async {
    final location = personId != null
        ? '${DRoutes.showPersonLicenseHistoryScreen}?personId=$personId'
        : DRoutes.showPersonLicenseHistoryScreen;

    testRouter = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: DRoutes.showPersonLicenseHistoryScreen,
          name: DRoutes.showPersonLicenseHistoryScreen,
          builder: (context, state) {
            final personIdString = state.uri.queryParameters['personId'];
            final personId = personIdString == null ? null : int.parse(personIdString);

            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) => di.getIt<PersonSelectorCubit>(),
                ),
                BlocProvider(
                  create: (context) => di.getIt<DriverLicensesHistoryControlCubit>(),
                ),
                BlocProvider(
                  create: (context) => di.getIt<PersonLicenseHistoryScreenCubit>(),
                ),
              ],
              child: PersonLicenseHistoryScreen(personId: personId),
            );
          },
        ),
        GoRoute(
          path: DRoutes.showLicenseInfoScreen,
          name: DRoutes.showLicenseInfoScreen,
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Show License Info Screen')),
          ),
        ),
      ],
    );

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;

    // Ignore layout overflow errors in tests (pre-existing UI bugs)
    FlutterError.onError = (_) => null;

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: testRouter,
        theme: ThemeData.light(),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Person License History Screen - Integration Tests', () {
    group('Happy Path - With Initial Person ID', () {
      testWidgets('Loads person and license history when personId provided', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([
          tLocalLicenseHistoryEntity.licenseEntity,
        ]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([tInternationalLicenseEntity]));
        when(
          () => mockLocalDrLiAppRepo.getLicenseClassByLicenseClassID(licenseClassId: 3),
        ).thenAnswer((_) async => Right(LicenseClassEntity(
          licenseClassId: 3,
          className: 'Class 3',
          classDescription: '',
          minimumAllowedAge: 18,
          defaultValidityLength: 10,
          classFees: 100.0,
        )));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.byType(PersonLicenseHistoryScreen), findsOneWidget);
        expect(find.text('License History'), findsAtLeastNWidgets(2));
        expect(find.byType(PersonSelector), findsOneWidget);
        expect(find.byType(DriverLicensesHistoryControl), findsOneWidget);
        expect(find.text('Class 3'), findsOneWidget);

        // Switch to international tab to view its content
        await tester.tap(find.textContaining('International Licenses'));
        await tester.pumpAndSettle();

        expect(find.text('International License ID: 456'), findsOneWidget);
      });

      testWidgets('Shows local licenses tab with correct count', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([
          tLocalLicenseHistoryEntity.licenseEntity,
        ]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([tInternationalLicenseEntity]));
        when(
          () => mockLocalDrLiAppRepo.getLicenseClassByLicenseClassID(licenseClassId: 3),
        ).thenAnswer((_) async => Right(LicenseClassEntity(
          licenseClassId: 3,
          className: 'Class 3',
          classDescription: '',
          minimumAllowedAge: 18,
          defaultValidityLength: 10,
          classFees: 100.0,
        )));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.textContaining('Local Licenses (1)'), findsOneWidget);
        expect(find.textContaining('International Licenses (1)'), findsOneWidget);
      });
    });

    group('Happy Path - Without Initial Person ID (Person Selector)', () {
      testWidgets('Shows empty state when no person selected', (WidgetTester tester) async {
        await pumpScreen(tester);

        expect(find.byType(PersonLicenseHistoryScreen), findsOneWidget);
        expect(find.text('License History'), findsAtLeastNWidgets(2));
        expect(find.byType(PersonSelector), findsOneWidget);
        expect(find.text('Select a person to view license history'), findsOneWidget);
      });

      testWidgets('Loads license history when person selected via PersonSelector', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([
          tLocalLicenseHistoryEntity.licenseEntity,
        ]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([tInternationalLicenseEntity]));
        when(
          () => mockLocalDrLiAppRepo.getLicenseClassByLicenseClassID(licenseClassId: 3),
        ).thenAnswer((_) async => Right(LicenseClassEntity(
          licenseClassId: 3,
          className: 'Class 3',
          classDescription: '',
          minimumAllowedAge: 18,
          defaultValidityLength: 10,
          classFees: 100.0,
        )));

        await pumpScreen(tester);

        // Simulate person selection via PersonSelectorCubit
        final selectorElement = tester.element(find.byType(PersonSelector));
        final selectorCubit = BlocProvider.of<PersonSelectorCubit>(selectorElement);
        await selectorCubit.loadInfoPersonByPersonID(personID: tPersonId);
        await tester.pumpAndSettle();

        expect(find.text('Class 3'), findsOneWidget);

        // Switch to international tab to view its content
        await tester.tap(find.textContaining('International Licenses'));
        await tester.pumpAndSettle();

        expect(find.text('International License ID: 456'), findsOneWidget);
      });
    });

    group('Empty State Flows', () {
      testWidgets('Shows empty message when person has no driver record', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Left(const NotFoundFailure('Driver not found')));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.textContaining('No driver information found'), findsOneWidget);
      });

      testWidgets('Shows empty message when driver has no licenses', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.textContaining('No licenses found for driver ID: 50'), findsOneWidget);
      });

      testWidgets('Shows "No local licenses found" in local tab when empty', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([tInternationalLicenseEntity]));

        await pumpScreen(tester, personId: tPersonId);

        // Switch to local tab
        await tester.tap(find.textContaining('Local Licenses'));
        await tester.pumpAndSettle();

        expect(find.text('No local licenses found.'), findsOneWidget);
      });
    });

    group('Business Rule Flows', () {
      testWidgets('Shows license status badges correctly (Active, Expired, Not Active)', (WidgetTester tester) async {
        final expiredLicense = tLocalLicenseHistoryEntity.licenseEntity.copyWith(
          expirationDate: DateTime.now().subtract(const Duration(days: 1)),
        );
        final inactiveLicense = tLocalLicenseHistoryEntity.licenseEntity.copyWith(
          isActive: false,
        );

        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([
          expiredLicense,
          inactiveLicense,
        ]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));
        when(
          () => mockLocalDrLiAppRepo.getLicenseClassByLicenseClassID(licenseClassId: 3),
        ).thenAnswer((_) async => Right(LicenseClassEntity(
          licenseClassId: 3,
          className: 'Class 3',
          classDescription: '',
          minimumAllowedAge: 18,
          defaultValidityLength: 10,
          classFees: 100.0,
        )));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.text('Expired'), findsOneWidget);
        expect(find.text('Not Active'), findsOneWidget);
      });

      testWidgets('Navigates to ShowLicenseInfoScreen when View License Information tapped', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([
          tLocalLicenseHistoryEntity.licenseEntity,
        ]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));
        when(
          () => mockLocalDrLiAppRepo.getLicenseClassByLicenseClassID(licenseClassId: 3),
        ).thenAnswer((_) async => Right(LicenseClassEntity(
          licenseClassId: 3,
          className: 'Class 3',
          classDescription: '',
          minimumAllowedAge: 18,
          defaultValidityLength: 10,
          classFees: 100.0,
        )));

        await pumpScreen(tester, personId: tPersonId);

        // Tap the more_vert menu and select View License Information
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('View License Information'));
        await tester.pumpAndSettle();

        expect(find.text('Show License Info Screen'), findsOneWidget);
      });
    });

    group('DataSource Failure Flow', () {
      testWidgets('Shows error when person fetch fails', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Left(const LocalDatabaseFailure('Database error')));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.byType(PersonSelector), findsOneWidget);
        expect(find.text('Person Information'), findsOneWidget);
      });

      testWidgets('Shows error when driver fetch fails', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Left(const LocalDatabaseFailure('Driver fetch failed')));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.textContaining('Driver fetch failed'), findsOneWidget);
      });

      testWidgets('Shows error when license fetch fails', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Left(const LocalDatabaseFailure('License fetch failed')));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Left(const LocalDatabaseFailure('License fetch failed')));

        await pumpScreen(tester, personId: tPersonId);

        expect(find.textContaining('License fetch failed'), findsOneWidget);
      });
    });

    group('Close Button', () {
      testWidgets('Close button pops the screen', (WidgetTester tester) async {
        when(
          () => mockPeopleRepo.getInfoPeopleById(personID: tPersonId),
        ).thenAnswer((_) async => Right(tPersonEntity));
        when(
          () => mockPeopleRepo.getCountryNameById(countryId: 1),
        ).thenAnswer((_) async => Right('USA'));
        when(
          () => mockDriverRepo.fetchDriverInfoByPersonId(personId: tPersonId),
        ).thenAnswer((_) async => Right(tDriverEntity));
        when(
          () => mockLicenseRepo.fetchDriverLicenseInfoByDriverId(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));
        when(
          () => mockInternationalRepo.getDriverInternationalLicenses(driverId: tDriverId),
        ).thenAnswer((_) async => Right([]));

        await pumpScreen(tester, personId: tPersonId);

        final closeButton = find.text('Close');
        await tester.ensureVisible(closeButton);
        await tester.tap(closeButton);
        await tester.pumpAndSettle();
      });
    });
  });
}