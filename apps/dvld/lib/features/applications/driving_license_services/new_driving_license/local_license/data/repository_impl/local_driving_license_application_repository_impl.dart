import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/data_sources/local_driving_license_application_local_data_source.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/data/models/local_driving_license_application_model.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_item_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/params/create_local_driving_license_application_params.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';

class LocalDrivingLicenseApplicationRepositoryImpl
    implements LocalDrivingLicenseApplicationRepository {
  const LocalDrivingLicenseApplicationRepositoryImpl(
    this._localDrLiApplicationLocalDataSource,
  );

  final LocalDrivingLicenseApplicationLocalDataSource
  _localDrLiApplicationLocalDataSource;

  @override
  Future<Either<Failure, int>> addNewLocalDrivingLicenseApplication({
    required LocalDrivingLicenseApplicationEntity
    localDrivingLicenseApplicationEntity,
  }) {
    return RepositoryGuard.run(() {
      final model = LocalDrivingLicenseApplicationModel.fromEntity(
        localDrivingLicenseApplicationEntity,
      );
      return _localDrLiApplicationLocalDataSource
          .addNewLocalDrivingLicenseApplication(
            localDrivingLicenseApplicationModel: model,
          );
    });
  }

  @override
  Future<Either<Failure, bool>> deleteLocalDrivingLicenseApplication({
    required int localDriLiceApplicationId,
  }) {
    return RepositoryGuard.run(() {
      return _localDrLiApplicationLocalDataSource
          .deleteLocalDrivingLicenseApplication(
            localDrLiAppId: localDriLiceApplicationId,
          );
    });
  }

  @override
  Future<Either<Failure, List<LocalDrivingLicenseApplicationListItemEntity>>>
  getAllLocalDrivingLicenseApplications() {
    return RepositoryGuard.run(() async {
      final result = await _localDrLiApplicationLocalDataSource
          .getAllLocalDrivingLicenseApplications();
      return result.map((e) => e.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, LocalDrivingLicenseApplicationEntity>>
  getLocalDrivingLicenseApplicationInfoByApplicationID({
    required int applicationId,
  }) {
    return RepositoryGuard.run(() async {
      final result = await _localDrLiApplicationLocalDataSource
          .getLocalDrivingLicenseApplicationInfoByApplicationID(
            applicationId: applicationId,
          );
      return result.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, LocalDrivingLicenseApplicationEntity>>
  getLocalDrivingLicenseApplicationInfoByID({
    required int localDriLiceApplicationId,
  }) {
    return RepositoryGuard.run(() async {
      final result = await _localDrLiApplicationLocalDataSource
          .getLocalDrivingLicenseApplicationInfoByID(
            localDriLiceApplicationId: localDriLiceApplicationId,
          );
      return result.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> updateLocalDrivingLicenseApplication({
    required LocalDrivingLicenseApplicationEntity
    localDrivingLicenseApplicationEntity,
  }) {
    return RepositoryGuard.run(() {
      final model = LocalDrivingLicenseApplicationModel.fromEntity(
        localDrivingLicenseApplicationEntity,
      );
      return _localDrLiApplicationLocalDataSource
          .updateLocalDrivingLicenseApplication(
            localDrivingLicenseApplicationModel: model,
          );
    });
  }

  @override
  Future<Either<Failure, List<LicenseClassEntity>>> getAllLicenseClasses() {
    return RepositoryGuard.run(() async {
      final result = await _localDrLiApplicationLocalDataSource
          .getAllLicenseClasses();
      return result.map((e) => e.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, int>> getInfoLicenseClassByName({
    required String licenseClassName,
  }) {
    return RepositoryGuard.run(() {
      return _localDrLiApplicationLocalDataSource.getInfoLicenseClassByName(
        nameLicenseClass: licenseClassName,
      );
    });
  }

  @override
  Future<Either<Failure, LicenseClassEntity>> getLicenseClassByLicenseClassID({
    required int licenseClassId,
  }) {
    return RepositoryGuard.run(() async {
      final result = await _localDrLiApplicationLocalDataSource
          .getLicenseClassByLicenseClassID(licenseClassId: licenseClassId);
      return result.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, int>>
  createLocalDrivingLicenseApplicationAndApplications(
    CreateLocalDrivingLicenseApplicationParams params,
  ) {
    return RepositoryGuard.run(() {
      final applicationModel = ApplicationModel.fromEntity(
        params.applicationEntity,
      );
      return _localDrLiApplicationLocalDataSource
          .createLocalDrivingLicenseApplicationAndApplications(
            applicationModel: applicationModel,
            licenseClassId: params.licenseClassId,
          );
    });
  }

  @override
  Future<Either<Failure, bool>>
  updateLocalDrivingLicenseApplicationAndApplications({
    required CreateLocalDrivingLicenseApplicationParams params,
  }) {
    return RepositoryGuard.run(() {
      final localAppId = params.localDriLiceApplicationId;
      if (localAppId == null) {
        throw const DatabaseQueryException(
          'Cannot update application without localDriLiceApplicationId.',
        );
      }

      final applicationModel = ApplicationModel.fromEntity(
        params.applicationEntity,
      );
      return _localDrLiApplicationLocalDataSource
          .updateLocalDrivingLicenseApplicationAndApplications(
            applicationModel: applicationModel,
            localDLApplicationId: localAppId,
            licenseClassId: params.licenseClassId,
          );
    });
  }

  @override
  Future<Either<Failure, bool>> deleteLocalDrLiApplicationAndApplication({
    required int localDriLiceApplicationId,
    required int applicationId,
  }) {
    return RepositoryGuard.run(() {
      return _localDrLiApplicationLocalDataSource
          .deleteLocalDrLiApplicationAndApplication(
            localDLApplicationId: localDriLiceApplicationId,
            applicationId: applicationId,
          );
    });
  }
}
