import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/licenses/detain_licenses/data/data_sources/detain_licenses_local_data_sources.dart';
import 'package:dvld/features/licenses/detain_licenses/data/models/detain_licenses_model.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/detain_licenses_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_item_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_param.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/repositories/detain_licenses_repository.dart';

class DetainLicenseRepositoryImpl implements DetainLicensesRepository {
  const DetainLicenseRepositoryImpl(this._localDataSource);

  final DetainLicensesLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, int>> addNewDetainLicense({
    required DetainLicensesEntity detainLicensesEntity,
  }) {
    return RepositoryGuard.run(() async {
      return _localDataSource.addNewDetainLicense(
        detainLicensesModel: DetainedLicensesModel.fromEntity(
          detainLicensesEntity,
        ),
      );
    });
  }

  @override
  Future<Either<Failure, List<DetainLicenseItemEntity>>>
  getAllDetainLicenses() {
    return RepositoryGuard.run(() async {
      final detainLicensesModels = await _localDataSource
          .getAllDetainLicenses();
      return detainLicensesModels.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, DetainLicensesEntity>> getDetainLicenseInfoByDetainId({
    required int detainId,
  }) {
    return RepositoryGuard.run(() async {
      final detainLicensesModel = await _localDataSource
          .getDetainLicenseInfoByDetainId(detainLicenseId: detainId);
      return detainLicensesModel.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, DetainLicensesEntity>>
  getDetainLicenseInfoByLicenseId({required int licenseId}) {
    return RepositoryGuard.run(() async {
      final detainLicensesModel = await _localDataSource
          .getDetainLicenseInfoByLicenseId(licenseId: licenseId);
      return detainLicensesModel.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> isLicenseDetained({required int licenseId}) {
    return RepositoryGuard.run(() async {
      return _localDataSource.isLicenseDetained(licenseId: licenseId);
    });
  }

  @override
  Future<Either<Failure, bool>> releaseDetainLicense({
    required DetainLicenseParam detainLicenseParam,
  }) {
    return RepositoryGuard.run(() async {
      return _localDataSource.releaseDetainLicense(
        detainLicenseParam: detainLicenseParam,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> updateDetainLicense({
    required DetainLicensesEntity detainLicensesEntity,
  }) {
    return RepositoryGuard.run(() async {
      return _localDataSource.updateDetainLicense(
        detainLicensesModel: DetainedLicensesModel.fromEntity(
          detainLicensesEntity,
        ),
      );
    });
  }
}
