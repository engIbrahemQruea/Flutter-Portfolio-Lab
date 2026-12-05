import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/release_detained_license/data/data_sources/release_detained_license_data_source.dart';
import 'package:dvld/features/applications/release_detained_license/domain/entities/param/release_detained_license_param.dart';
import 'package:dvld/features/applications/release_detained_license/domain/repositories/release_detained_license_repository.dart';

class ReleaseDetainedLicenseRepositoryImpl
    implements ReleaseDetainedLicenseRepository {
  const ReleaseDetainedLicenseRepositoryImpl(
    this._releaseDetainedLicenseDataSource,
  );

  final ReleaseDetainedLicenseDataSource _releaseDetainedLicenseDataSource;

  @override
  Future<Either<Failure, int>> releaseDetainedLicense({
    required ReleaseDetainedLicenseParam params,
  }) {
    return RepositoryGuard.run(() async {
      return _releaseDetainedLicenseDataSource.releaseDetainLicense(
        param: params,
      );
    });
  }
}
