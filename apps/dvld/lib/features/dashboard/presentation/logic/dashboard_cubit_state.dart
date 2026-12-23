part of 'dashboard_cubit.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardCubitState extends Equatable {
  const DashboardCubitState({
    required this.status,
    required this.totalPeople,
    required this.totalApplications,
    required this.totalDrivers,
    required this.totalLicenses,
    required this.totalTests,
    required this.totalUsers,
    required this.applicationsByStatus,
    required this.applicationsByType,
    required this.testsByResult,
    required this.licensesByClass,
    required this.recentApplications,
    required this.recentLicenses,
    this.errorMessage,
  });

  const DashboardCubitState.initial()
      : status = DashboardStatus.initial,
        totalPeople = 0,
        totalApplications = 0,
        totalDrivers = 0,
        totalLicenses = 0,
        totalTests = 0,
        totalUsers = 0,
        applicationsByStatus = const {},
        applicationsByType = const {},
        testsByResult = const {},
        licensesByClass = const {},
        recentApplications = const [],
        recentLicenses = const [],
        errorMessage = null;

  final DashboardStatus status;
  final int totalPeople;
  final int totalApplications;
  final int totalDrivers;
  final int totalLicenses;
  final int totalTests;
  final int totalUsers;
  final Map<int, int> applicationsByStatus;
  final Map<int, int> applicationsByType;
  final Map<int, int> testsByResult;
  final Map<int, int> licensesByClass;
  final List<DashboardApplicationEntity> recentApplications;
  final List<DashboardLicenseEntity> recentLicenses;
  final String? errorMessage;

  bool get isLoading => status == DashboardStatus.loading;
  bool get isSuccess => status == DashboardStatus.success;
  bool get isFailure => status == DashboardStatus.failure;

  DashboardCubitState copyWith({
    DashboardStatus? status,
    int? totalPeople,
    int? totalApplications,
    int? totalDrivers,
    int? totalLicenses,
    int? totalTests,
    int? totalUsers,
    Map<int, int>? applicationsByStatus,
    Map<int, int>? applicationsByType,
    Map<int, int>? testsByResult,
    Map<int, int>? licensesByClass,
    List<DashboardApplicationEntity>? recentApplications,
    List<DashboardLicenseEntity>? recentLicenses,
    String? errorMessage,
  }) {
    return DashboardCubitState(
      status: status ?? this.status,
      totalPeople: totalPeople ?? this.totalPeople,
      totalApplications: totalApplications ?? this.totalApplications,
      totalDrivers: totalDrivers ?? this.totalDrivers,
      totalLicenses: totalLicenses ?? this.totalLicenses,
      totalTests: totalTests ?? this.totalTests,
      totalUsers: totalUsers ?? this.totalUsers,
      applicationsByStatus: applicationsByStatus ?? this.applicationsByStatus,
      applicationsByType: applicationsByType ?? this.applicationsByType,
      testsByResult: testsByResult ?? this.testsByResult,
      licensesByClass: licensesByClass ?? this.licensesByClass,
      recentApplications: recentApplications ?? this.recentApplications,
      recentLicenses: recentLicenses ?? this.recentLicenses,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        totalPeople,
        totalApplications,
        totalDrivers,
        totalLicenses,
        totalTests,
        totalUsers,
        applicationsByStatus,
        applicationsByType,
        testsByResult,
        licensesByClass,
        recentApplications,
        recentLicenses,
        errorMessage,
      ];
}
