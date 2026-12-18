import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:dvld/features/drivers/domain/repositories/drivers_repository.dart';
import 'package:dvld/features/drivers/domain/use_cases/fetch_all_drivers_use_case.dart';
import 'package:dvld/features/drivers/ui/logic/drivers_screen_cubit/drivers_screen_cubit.dart';
import 'package:dvld/features/drivers/ui/screen/drivers_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:mocktail/mocktail.dart';

class MockDriversRepository extends Mock implements DriversRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockDriversRepository mockDriversRepo;
  late GoRouter testRouter;

  final DateTime testDate = DateTime(2024, 1, 1);

  final tDriversList = [
    DriversItemEntity(
      driverID: 1,
      personID: 10,
      nationalNo: '123456789',
      fullName: 'John Doe',
      createdDate: testDate,
      numberOfActiveLicenses: 2,
    ),
    DriversItemEntity(
      driverID: 2,
      personID: 20,
      nationalNo: '987654321',
      fullName: 'Jane Smith',
      createdDate: testDate,
      numberOfActiveLicenses: 1,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(<DriversItemEntity>[]);
  });

  setUp(() async {
    mockDriversRepo = MockDriversRepository();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<DriversRepository>(mockDriversRepo);

    di.getIt.registerLazySingleton<FetchAllDriversUseCase>(
      () => FetchAllDriversUseCase(di.getIt<DriversRepository>()),
    );

    di.getIt.registerFactory<DriversScreenCubit>(
      () => DriversScreenCubit(di.getIt<FetchAllDriversUseCase>())..fetchAllDrivers(),
    );

    testRouter = GoRouter(
      initialLocation: '/drivers',
      routes: [
        GoRoute(
          path: '/drivers',
          builder: (context, state) => BlocProvider(
            create: (context) => di.getIt<DriversScreenCubit>(),
            child: const DriversScreen(),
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

  group('Drivers Feature - End-to-End Integration Tests', () {
    testWidgets('Happy Path - Fetches and displays drivers successfully', (WidgetTester tester) async {
      when(() => mockDriversRepo.fetchAllDrivers())
          .thenAnswer((_) async => Right(tDriversList));

      await pumpScreen(tester);

      expect(find.byType(DriversScreen), findsOneWidget);
      expect(find.text('Manage Drivers'), findsOneWidget);
      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('Jane Smith'), findsOneWidget);
    });

    testWidgets('DataSource Failure Flow - Displays database error when fetch fails', (WidgetTester tester) async {
      when(() => mockDriversRepo.fetchAllDrivers())
          .thenAnswer((_) async => Left(LocalDatabaseFailure('Failed to load drivers')));

      await pumpScreen(tester);

      expect(find.byType(DriversScreen), findsOneWidget);
      expect(find.text('Failed to load drivers'), findsOneWidget);
    });
  });
}
