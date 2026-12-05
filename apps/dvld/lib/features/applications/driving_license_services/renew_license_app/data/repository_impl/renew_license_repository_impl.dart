import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/data/data_sources/renew_license_data_sources.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/params/type_def.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/repositories/renew_license_repository.dart';

class RenewLicenseRepositoryImpl implements RenewLicenseRepository {
  const RenewLicenseRepositoryImpl(this._renewLicenseDataSource);

  final RenewLicenseDataSource _renewLicenseDataSource;

  @override
  Future<Either<Failure, RenewLicenseResult>> createRenewLicense({
    required RenewLicenseParam licenseParam,
  }) {
    return RepositoryGuard.run(() {
      return _renewLicenseDataSource.createRenewLicense(
        licenseParam: licenseParam,
      );
    });
  }
}
