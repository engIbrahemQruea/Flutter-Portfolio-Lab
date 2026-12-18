import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
import 'package:dvld/features/applications/applications_core/domain/use_cases/get_application_info_by_id_use_case.dart';
import 'package:dvld/features/applications/applications_core/ui/widgets/application_basic_info/application_basic_info.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:flutter/material.dart' hide Scaffold, MaterialApp, ThemeData, AlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:mocktail/mocktail.dart';

class MockApplicationsRepository extends Mock implements ApplicationsRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockApplicationsRepository mockAppsRepo;

  final tApplicationEntity = ApplicationEntity(
    applicationId: 1,
    applicantPersonId: 100,
    applicationDate: DateTime(2024, 1, 1),
    applicationTypeId: 1,
    applicationStatus: ApplicationStatus.newApp,
    lastStatusDate: DateTime(2024, 1, 1),
    paidFees: 25.0,
    createdByUserId: 42,
  );

  final tPersonEntity = PeopleEntity(
    personId: 100,
    nationalNo: '123456789',
    firstName: 'John',
    secondName: 'M.',
    thirdName: '',
    lastName: 'Doe',
    dateOfBirth: '1990-01-01',
    gender: 1,
    address: 'Test Address',
    phone: '1234567890',
    email: 'john@test.com',
    nationalityCountryId: 1,
    imagePath: null,
  );

  final tApplicationTypeEntity = const ApplicationTypeEntity(
    applicationTypeId: 1,
    applicationTypeTitle: 'Test Type',
    applicationTypeFees: 25.0,
  );

  final tUserEntity = const UserEntity(
    userID: 42,
    personID: 100,
    userName: 'admin',
    password: 'password',
    isActive: true,
  );

  setUpAll(() {
    registerFallbackValue(tApplicationEntity);
  });

  setUp(() async {
    mockAppsRepo = MockApplicationsRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<ApplicationsRepository>(mockAppsRepo);

    di.getIt.registerLazySingleton<GetApplicationInfoByIDUseCase>(
      () => GetApplicationInfoByIDUseCase(di.getIt<ApplicationsRepository>()),
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  group('Applications Core Feature - End-to-End Integration Tests', () {
    testWidgets('ApplicationBasicInfo renders application details when data is successfully fetched', (WidgetTester tester) async {
      when(() => mockAppsRepo.getApplicationInfoByID(applicationId: 1))
          .thenAnswer((_) async => Right(tApplicationEntity));

      await tester.pumpWidget(
        mui.MaterialApp(
          home: mui.Scaffold(
            body: FutureBuilder<Either<Failure, ApplicationEntity>>(
              future: di.getIt<GetApplicationInfoByIDUseCase>().call(1),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                  return snapshot.data!.fold(
                    (failure) => Text(failure.message),
                    (app) => ApplicationBasicInfo(
                      application: app,
                      person: tPersonEntity,
                      applicationType: tApplicationTypeEntity,
                      createdByUser: tUserEntity,
                    ),
                  );
                }
                return const CircularProgressIndicator();
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ApplicationBasicInfo), findsOneWidget);
      expect(find.text('1'), findsWidgets); // Application ID
      expect(find.text('25.0'), findsWidgets); // Paid Fees
    });

    testWidgets('Handles datasource failure cleanly', (WidgetTester tester) async {
      when(() => mockAppsRepo.getApplicationInfoByID(applicationId: 1))
          .thenAnswer((_) async => Left(const LocalDatabaseFailure('Database error')));

      await tester.pumpWidget(
        mui.MaterialApp(
          home: mui.Scaffold(
            body: FutureBuilder<Either<Failure, ApplicationEntity>>(
              future: di.getIt<GetApplicationInfoByIDUseCase>().call(1),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                  return snapshot.data!.fold(
                    (failure) => mui.Text(failure.message),
                    (app) => ApplicationBasicInfo(
                      application: app,
                      person: tPersonEntity,
                      applicationType: tApplicationTypeEntity,
                      createdByUser: tUserEntity,
                    ),
                  );
                }
                return const CircularProgressIndicator();
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Database error'), findsOneWidget);
    });
  });
}
