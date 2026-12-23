import 'package:equatable/equatable.dart';

class DashboardApplicationEntity extends Equatable {
  const DashboardApplicationEntity({
    required this.applicationId,
    required this.applicantPersonId,
    required this.applicationDate,
    required this.applicationTypeId,
    required this.applicationStatus,
    required this.paidFees,
  });

  final int applicationId;
  final int applicantPersonId;
  final String applicationDate;
  final int applicationTypeId;
  final int applicationStatus;
  final double paidFees;

  @override
  List<Object?> get props => [
        applicationId,
        applicantPersonId,
        applicationDate,
        applicationTypeId,
        applicationStatus,
        paidFees,
      ];
}

class DashboardLicenseEntity extends Equatable {
  const DashboardLicenseEntity({
    required this.licenseId,
    required this.applicationId,
    required this.driverId,
    required this.licenseClass,
    required this.issueDate,
    required this.expirationDate,
    required this.isActive,
  });

  final int licenseId;
  final int applicationId;
  final int driverId;
  final int licenseClass;
  final String issueDate;
  final String expirationDate;
  final bool isActive;

  @override
  List<Object?> get props => [
        licenseId,
        applicationId,
        driverId,
        licenseClass,
        issueDate,
        expirationDate,
        isActive,
      ];
}

class DashboardSummaryEntity extends Equatable {
  const DashboardSummaryEntity({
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
  });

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

  @override
  List<Object?> get props => [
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
      ];
}
