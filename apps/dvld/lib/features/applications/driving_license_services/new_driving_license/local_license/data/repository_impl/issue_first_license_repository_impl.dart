import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/issue_first_license/issue_first_license_data_source.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/issue_first_license_repository.dart';

class IssueFirstLicenseRepositoryImpl implements IssueFirstLicenseRepository {
  const IssueFirstLicenseRepositoryImpl(this._dataSource);

  final IssueFirstLicenseDataSource _dataSource;

  @override
  Future<Either<Failure, int>> issueFirstLicense({
    required int localDLApplicationId,
    String? notes,
    required int createdByUserId,
  }) {
    return RepositoryGuard.run(() {
      return _dataSource.issueFirstLicense(
        localDLApplicationId: localDLApplicationId,
        notes: notes,
        createdByUserId: createdByUserId,
      );
    });
  }
}
