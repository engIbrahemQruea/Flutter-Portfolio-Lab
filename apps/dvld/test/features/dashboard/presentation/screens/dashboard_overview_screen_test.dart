import 'package:bloc_test/bloc_test.dart';
import 'package:dvld/features/dashboard/presentation/logic/dashboard_cubit.dart';
import 'package:dvld/features/dashboard/presentation/screens/dashboard_overview_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:material_ui/material_ui.dart';

class MockDashboardCubit extends MockCubit<DashboardCubitState>
    implements DashboardCubit {}

void main() {
  late MockDashboardCubit mockDashboardCubit;

  setUp(() {
    mockDashboardCubit = MockDashboardCubit();
    when(() => mockDashboardCubit.state).thenReturn(
      const DashboardCubitState(
        status: DashboardStatus.success,
        totalPeople: 10,
        totalApplications: 5,
        totalDrivers: 4,
        totalLicenses: 3,
        totalTests: 8,
        totalUsers: 2,
        applicationsByStatus: {1: 3, 3: 2},
        applicationsByType: {1: 5},
        testsByResult: {1: 6, 0: 2},
        licensesByClass: {3: 3},
        recentApplications: [],
        recentLicenses: [],
      ),
    );
  });

  testWidgets('DashboardOverviewScreen renders correctly in narrow layout (360x800)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<DashboardCubit>.value(
          value: mockDashboardCubit,
          child: const DashboardOverviewScreen(),
        ),
      ),
    );

    expect(find.text('Welcome to DVLD System'), findsOneWidget);
    expect(find.text('System Statistics Overview'), findsOneWidget);
    expect(find.text('Total People'), findsOneWidget);
    expect(find.text('10'), findsAtLeastNWidgets(1));
  });

  testWidgets('DashboardOverviewScreen renders correctly in wide layout (1280x800)',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<DashboardCubit>.value(
          value: mockDashboardCubit,
          child: const DashboardOverviewScreen(),
        ),
      ),
    );

    expect(find.text('Welcome to DVLD System'), findsOneWidget);
    expect(find.text('System Statistics Overview'), findsOneWidget);
    expect(find.text('Total People'), findsOneWidget);
  });
}
