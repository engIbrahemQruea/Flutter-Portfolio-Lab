import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dvld/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:dvld/features/dashboard/domain/use_cases/get_dashboard_summary_use_case.dart';

part 'dashboard_cubit_state.dart';

class DashboardCubit extends Cubit<DashboardCubitState> {
  DashboardCubit(this._getDashboardSummaryUseCase)
      : super(const DashboardCubitState.initial());

  final GetDashboardSummaryUseCase _getDashboardSummaryUseCase;

  Future<void> loadDashboardData() async {
    emit(state.copyWith(status: DashboardStatus.loading));

    final result = await _getDashboardSummaryUseCase();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DashboardStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          status: DashboardStatus.success,
          totalPeople: summary.totalPeople,
          totalApplications: summary.totalApplications,
          totalDrivers: summary.totalDrivers,
          totalLicenses: summary.totalLicenses,
          totalTests: summary.totalTests,
          totalUsers: summary.totalUsers,
          applicationsByStatus: summary.applicationsByStatus,
          applicationsByType: summary.applicationsByType,
          testsByResult: summary.testsByResult,
          licensesByClass: summary.licensesByClass,
          recentApplications: summary.recentApplications,
          recentLicenses: summary.recentLicenses,
        ),
      ),
    );
  }
}
