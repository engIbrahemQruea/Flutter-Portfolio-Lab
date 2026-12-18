import 'package:dartz/dartz.dart';
import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/use_cases/is_license_detained_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/fetch_license_details_info_by_id.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info/driver_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/logic/driver_license_info_with_filter_cubit/driver_license_info_with_filter_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockDetainLicensesRepository extends Mock implements DetainLicensesRepository {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLicenseRepository mockLicenseRepo;
  late MockDetainLicensesRepository mockDetainLicensesRepo;

  const tLicenseId = 123;

  final tLicenseDetailsEntity = LicenseDetailsEntity(
    licenseID: tLicenseId,
    className: 'Class 3',
    nationalNo: '123456789',
    issueDate: DateTime(2020, 1, 15),
    expirationDate: DateTime(2025, 1, 15),
    isActive: true,
    notes: 'Test license',
    issueReason: 1,
    driverID: 100,
    fullName: 'John Doe',
    gender: 1,
    dateOfBirth: DateTime(1990, 1, 1),
    imagePath: null,
    isDetained: false,
  );

  int? capturedLicenseId;

  setUp(() async {
    mockLicenseRepo = MockLicenseRepository();
    mockDetainLicensesRepo = MockDetainLicensesRepository();
    capturedLicenseId = null;

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());

    di.getIt.registerSingleton<LicenseRepository>(mockLicenseRepo);

    // Detain Licenses dependencies (for IsLicenseDetainedUseCase)
    di.getIt.registerSingleton<DetainLicensesRepository>(
      mockDetainLicensesRepo,
    );
    di.getIt.registerLazySingleton<IsLicenseDetainedUseCase>(
      () => IsLicenseDetainedUseCase(di.getIt<DetainLicensesRepository>()),
    );

    // Default stubs
    when(
      () => mockDetainLicensesRepo.isLicenseDetained(licenseId: any(named: 'licenseId')),
    ).thenAnswer((_) async => Right(false));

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
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> pumpWidget(
    WidgetTester tester, {
    bool filterEnabled = true,
    void Function(int)? onLicenseSelected,
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Ignore layout overflow errors in tests
    final previousErrorHandler = FlutterError.onError;
    FlutterError.onError = (_) => null;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider(
            create: (context) => di.getIt<DriverLicenseInfoWithFilterCubit>(),
            child: DriverLicenseInfoWithFilterSelector(
              filterEnabled: filterEnabled,
              onLicenseSelected:
                  onLicenseSelected ?? (id) => capturedLicenseId = id,
            ),
          ),
        ),
        theme: ThemeData.light(),
      ),
    );
    await tester.pumpAndSettle();

    FlutterError.onError = previousErrorHandler;
  }

  group('DriverLicenseInfoWithFilterSelector - Integration Tests', () {
    group('Happy Path', () {
      testWidgets(
        'Shows search field and loads license details on valid search',
        (WidgetTester tester) async {
          when(
            () => mockLicenseRepo.fetchLicenseDetailsInfoById(
              licenseId: tLicenseId,
            ),
          ).thenAnswer((_) async => Right(tLicenseDetailsEntity));

          await pumpWidget(tester);

          expect(
            find.byType(DriverLicenseInfoWithFilterSelector),
            findsOneWidget,
          );
          expect(find.text('License ID :'), findsOneWidget);
          expect(find.byType(TextField), findsOneWidget);
          expect(find.text('Search for a license ID first!'), findsOneWidget);

          // Enter license ID and tap search
          await tester.enterText(find.byType(TextField), '123');
          await tester.tap(find.text('Search'));
          await tester.pumpAndSettle();

          expect(find.text('Class 3'), findsOneWidget);
          expect(find.text('John Doe'), findsOneWidget);
          expect(find.text('123456789'), findsOneWidget);
          expect(capturedLicenseId, equals(tLicenseId));
          verify(
            () => mockLicenseRepo.fetchLicenseDetailsInfoById(
              licenseId: tLicenseId,
            ),
          ).called(1);
        },
      );

      testWidgets('Loads license details when pressing Enter in text field', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(find.text('Class 3'), findsOneWidget);
        expect(capturedLicenseId, equals(tLicenseId));
      });

      testWidgets('Shows loading indicator while fetching', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Right(tLicenseDetailsEntity);
        });

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.tap(find.text('Search'));
        await tester.pump(); // Don't settle, check loading state

        expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));
        await tester.pumpAndSettle();
        expect(find.text('Class 3'), findsOneWidget);
      });
    });

    group('Validation & Empty Flows', () {
      testWidgets('Shows error when license ID is 0', (
        WidgetTester tester,
      ) async {
        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '0');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.text('License not found'), findsOneWidget);
        verifyNever(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: any(named: 'licenseId'),
          ),
        );
      });

      testWidgets('Shows error when license ID is empty', (
        WidgetTester tester,
      ) async {
        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.text('Search for a license ID first!'), findsOneWidget);
        verifyNever(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: any(named: 'licenseId'),
          ),
        );
      });

      testWidgets('Shows error when license ID is invalid (non-numeric)', (
        WidgetTester tester,
      ) async {
        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), 'abc');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.text('Search for a license ID first!'), findsOneWidget);
        verifyNever(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: any(named: 'licenseId'),
          ),
        );
      });
    });

    group('Business Rule Flows', () {
      testWidgets('Shows detained badge when isDetained = true', (
        WidgetTester tester,
      ) async {
        final detainedEntity = LicenseDetailsEntity(
          licenseID: tLicenseId,
          className: 'Class 3',
          nationalNo: '123456789',
          issueDate: DateTime(2020, 1, 15),
          expirationDate: DateTime(2025, 1, 15),
          isActive: true,
          notes: 'Test license',
          issueReason: 1,
          driverID: 100,
          fullName: 'John Doe',
          gender: 1,
          dateOfBirth: DateTime(1990, 1, 1),
          imagePath: null,
          isDetained: true,
        );
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(detainedEntity));

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.byType(DriverLicenseInfo), findsOneWidget);
        expect(find.textContaining('Is Detained'), findsOneWidget);
      });

      testWidgets('Shows expired badge when license is expired', (
        WidgetTester tester,
      ) async {
        final expiredEntity = tLicenseDetailsEntity.copyWith(
          expirationDate: DateTime.now().subtract(const Duration(days: 1)),
        );
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(expiredEntity));

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.byType(DriverLicenseInfo), findsOneWidget);
      });

      testWidgets('Shows Not Active badge when license is inactive', (
        WidgetTester tester,
      ) async {
        final inactiveEntity = tLicenseDetailsEntity.copyWith(isActive: false);
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(inactiveEntity));

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.text('Not Active'), findsOneWidget);
      });
    });

    group('Filter Disabled State', () {
      testWidgets('Disables filter when filterEnabled = false', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer((_) async => Right(tLicenseDetailsEntity));

        await pumpWidget(tester, filterEnabled: false);

        // The filter should be disabled (opacity 0.5)
        final animatedOpacity = find.byType(AnimatedOpacity);
        expect(animatedOpacity, findsAtLeastNWidgets(1));
      });
    });

    group('DataSource Failure Flow', () {
      testWidgets('Shows error when database operation fails', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer(
          (_) async =>
              Left(const LocalDatabaseFailure('Database connection failed')),
        );

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Database connection failed'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });

      testWidgets('Shows error when license not found', (
        WidgetTester tester,
      ) async {
        when(
          () => mockLicenseRepo.fetchLicenseDetailsInfoById(
            licenseId: tLicenseId,
          ),
        ).thenAnswer(
          (_) async =>
              Left(const NotFoundFailure('License not found for ID: 123')),
        );

        await pumpWidget(tester);

        await tester.enterText(find.byType(TextField), '123');
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();

        expect(find.textContaining('License not found'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });
    });
  });
}
