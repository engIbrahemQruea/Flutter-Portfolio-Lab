import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_local_data_source.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';

class LicenseRepositoryImpl implements LicenseRepository {
  LicenseRepositoryImpl(this._localDataSource);

  final LicenseLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, int>> addNewLicense({
    required LicenseEntity licenseEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = LicenseModel.fromEntity(licenseEntity);
      return _localDataSource.addNewLicense(licenseModel: model);
    });
  }

  @override
  Future<Either<Failure, bool>> deactivateLicense({
    required int licenseId,
  }) {
    return RepositoryGuard.run(() async {
      return _localDataSource.deactivateLicense(licenseId: licenseId);
    });
  }

  @override
  Future<Either<Failure, int?>> fetchActiveLicenseIDByPersonId({
    required int personId,
    required int licenseClassId,
  }) {
    return RepositoryGuard.run(() async {
      return _localDataSource.fetchActiveLicenseIDByPersonId(
        personId: personId,
        licenseClassId: licenseClassId,
      );
    });
  }

  @override
  Future<Either<Failure, List<LicenseEntity>>> fetchAllLicenses() {
    return RepositoryGuard.run(() async {
      final models = await _localDataSource.fetchAllLicenses();
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<LicenseEntity>>>
  fetchDriverLicenseInfoByDriverId({required int driverId}) {
    return RepositoryGuard.run(() async {
      final models = await _localDataSource.fetchDriverLicenseInfoByDriverId(
        driverId: driverId,
      );
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, LicenseEntity>> fetchLicenseInfoById({
    required int licenseId,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _localDataSource.fetchLicenseInfoById(
        licenseId: licenseId,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, int?>> fetchLicenseIdByLocalAppId({
    required int localDLAppId,
  }) {
    return RepositoryGuard.run(() async {
      return _localDataSource.fetchLicenseIdByLocalAppId(localDLAppId);
    });
  }

  @override
  Future<Either<Failure, LicenseDetailsEntity>> fetchLicenseDetailsInfoById({
    required int licenseId,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _localDataSource.fetchLicenseDetailsInfoById(
        licenseId: licenseId,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> updateLicense({
    required LicenseEntity licenseEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = LicenseModel.fromEntity(licenseEntity);
      return _localDataSource.updateLicense(licenseModel: model);
    });
  }
}