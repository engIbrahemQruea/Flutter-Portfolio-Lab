import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:dvld/features/dashboard/domain/use_cases/get_dashboard_summary_use_case.dart';
import 'package:dvld/features/dashboard/presentation/logic/dashboard_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDashboardSummaryUseCase extends Mock
    implements GetDashboardSummaryUseCase {}

void main() {
  late MockGetDashboardSummaryUseCase mockGetDashboardSummaryUseCase;
  late DashboardCubit dashboardCubit;

  setUp(() {
    mockGetDashboardSummaryUseCase = MockGetDashboardSummaryUseCase();
    dashboardCubit = DashboardCubit(mockGetDashboardSummaryUseCase);
  });

  tearDown(() {
    dashboardCubit.close();
  });

  group('DashboardCubit', () {
    test('initial state is DashboardCubitState.initial', () {
      expect(dashboardCubit.state.status, DashboardStatus.initial);
      expect(dashboardCubit.state.totalPeople, 0);
      expect(dashboardCubit.state.totalApplications, 0);
      expect(dashboardCubit.state.totalDrivers, 0);
      expect(dashboardCubit.state.totalLicenses, 0);
      expect(dashboardCubit.state.totalTests, 0);
      expect(dashboardCubit.state.totalUsers, 0);
    });

    const mockSummary = DashboardSummaryEntity(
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
    );

    blocTest<DashboardCubit, DashboardCubitState>(
      'emits [loading, success] with correct counts when data loads successfully',
      build: () {
        when(() => mockGetDashboardSummaryUseCase.call())
            .thenAnswer((_) async => const Right(mockSummary));
        return dashboardCubit;
      },
      act: (cubit) => cubit.loadDashboardData(),
      expect: () => [
        isA<DashboardCubitState>().having(
          (s) => s.status,
          'status',
          DashboardStatus.loading,
        ),
        isA<DashboardCubitState>()
            .having((s) => s.status, 'status', DashboardStatus.success)
            .having((s) => s.totalPeople, 'totalPeople', 10)
            .having((s) => s.totalApplications, 'totalApplications', 5)
            .having((s) => s.totalDrivers, 'totalDrivers', 4)
            .having((s) => s.totalLicenses, 'totalLicenses', 3)
            .having((s) => s.totalTests, 'totalTests', 8)
            .having((s) => s.totalUsers, 'totalUsers', 2),
      ],
    );

    blocTest<DashboardCubit, DashboardCubitState>(
      'emits [loading, failure] when loading fails',
      build: () {
        when(() => mockGetDashboardSummaryUseCase.call()).thenAnswer(
          (_) async => const Left(LocalDatabaseFailure('DB Error')),
        );
        return dashboardCubit;
      },
      act: (cubit) => cubit.loadDashboardData(),
      expect: () => [
        isA<DashboardCubitState>().having(
          (s) => s.status,
          'status',
          DashboardStatus.loading,
        ),
        isA<DashboardCubitState>()
            .having((s) => s.status, 'status', DashboardStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', 'DB Error'),
      ],
    );
  });
}
