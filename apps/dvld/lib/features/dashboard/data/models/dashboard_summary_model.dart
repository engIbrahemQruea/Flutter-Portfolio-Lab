import 'package:dvld/features/dashboard/domain/entities/dashboard_summary_entity.dart';

class DashboardApplicationModel extends DashboardApplicationEntity {
  const DashboardApplicationModel({
    required super.applicationId,
    required super.applicantPersonId,
    required super.applicationDate,
    required super.applicationTypeId,
    required super.applicationStatus,
    required super.paidFees,
  });

  factory DashboardApplicationModel.fromMap(Map<String, dynamic> map) {
    return DashboardApplicationModel(
      applicationId: map['application_id'] as int? ?? 0,
      applicantPersonId: map['applicant_person_id'] as int? ?? 0,
      applicationDate: map['application_date'] as String? ?? '',
      applicationTypeId: map['application_type_id'] as int? ?? 0,
      applicationStatus: map['application_status'] as int? ?? 1,
      paidFees: (map['paid_fees'] as num?)?.toDouble() ?? 0.0,
    );
  }

  DashboardApplicationEntity mapToEntity() => this;
}

class DashboardLicenseModel extends DashboardLicenseEntity {
  const DashboardLicenseModel({
    required super.licenseId,
    required super.applicationId,
    required super.driverId,
    required super.licenseClass,
    required super.issueDate,
    required super.expirationDate,
    required super.isActive,
  });

  factory DashboardLicenseModel.fromMap(Map<String, dynamic> map) {
    return DashboardLicenseModel(
      licenseId: map['license_id'] as int? ?? 0,
      applicationId: map['application_id'] as int? ?? 0,
      driverId: map['driver_id'] as int? ?? 0,
      licenseClass: map['license_class'] as int? ?? 1,
      issueDate: map['issue_date'] as String? ?? '',
      expirationDate: map['expiration_date'] as String? ?? '',
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }

  DashboardLicenseEntity mapToEntity() => this;
}

class DashboardSummaryModel extends DashboardSummaryEntity {
  const DashboardSummaryModel({
    required super.totalPeople,
    required super.totalApplications,
    required super.totalDrivers,
    required super.totalLicenses,
    required super.totalTests,
    required super.totalUsers,
    required super.applicationsByStatus,
    required super.applicationsByType,
    required super.testsByResult,
    required super.licensesByClass,
    required super.recentApplications,
    required super.recentLicenses,
  });

  DashboardSummaryEntity mapToEntity() => this;
}
