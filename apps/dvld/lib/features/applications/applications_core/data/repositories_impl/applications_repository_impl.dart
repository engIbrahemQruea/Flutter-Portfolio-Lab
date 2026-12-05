import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/applications_core/data/data_sources/application_local_data_source.dart';
import 'package:dvld/features/applications/applications_core/data/models/application_model.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';

class ApplicationsRepositoryImpl implements ApplicationsRepository {
  const ApplicationsRepositoryImpl(this._applicationLocalDataSource);

  final ApplicationLocalDataSource _applicationLocalDataSource;

  @override
  Future<Either<Failure, int>> addNewApplication({
    required ApplicationEntity applicationEntity,
  }) {
    return RepositoryGuard.run(() {
      final applicationModelInput = ApplicationModel.fromEntity(
        applicationEntity,
      );
      return _applicationLocalDataSource.addNewApplication(
        applicationModel: applicationModelInput,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> deleteApplication({
    required int applicationId,
  }) {
    return RepositoryGuard.run(() {
      return _applicationLocalDataSource.deleteApplication(
        applicationId: applicationId,
      );
    });
  }

  @override
  Future<Either<Failure, int>> getActiveApplicationsID({
    required int personId,
    required int applicationTypeId,
  }) {
    return RepositoryGuard.run(() {
      return _applicationLocalDataSource.getActiveApplicationID(
        personId: personId,
        applicationTypeId: applicationTypeId,
      );
    });
  }

  @override
  Future<Either<Failure, int>> getActiveApplicationsIDForLicenseClass({
    required int personId,
    required int applicationTypeId,
    required int licenseClassId,
  }) {
    return RepositoryGuard.run(() {
      return _applicationLocalDataSource.getActiveApplicationIDForLicenseClass(
        personId: personId,
        applicationTypeId: applicationTypeId,
        licenseClassId: licenseClassId,
      );
    });
  }

  @override
  Future<Either<Failure, List<ApplicationEntity>>> getAllApplications() {
    return RepositoryGuard.run(() async {
      final models = await _applicationLocalDataSource.getAllApplications();
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, ApplicationEntity>> getApplicationInfoByID({
    required int applicationId,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _applicationLocalDataSource.getApplicationInfoByID(
        applicationId: applicationId,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> isApplicationExists({
    required int applicationId,
  }) {
    return RepositoryGuard.run(() {
      return _applicationLocalDataSource.isApplicationExist(
        applicationId: applicationId,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> updateApplication({
    required ApplicationEntity applicationEntity,
  }) {
    return RepositoryGuard.run(() {
      final applicationModelInput = ApplicationModel.fromEntity(
        applicationEntity,
      );
      return _applicationLocalDataSource.updateApplication(
        applicationModel: applicationModelInput,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> updateApplicationStatus({
    required int applicationId,
    required int newStatus,
  }) {
    return RepositoryGuard.run(() {
      return _applicationLocalDataSource.updateApplicationStatus(
        applicationId: applicationId,
        status: newStatus,
      );
    });
  }
}
