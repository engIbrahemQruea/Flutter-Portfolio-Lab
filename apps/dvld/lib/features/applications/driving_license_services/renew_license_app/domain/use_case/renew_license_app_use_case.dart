import 'package:dartz/dartz.dart';
import 'package:dvld/core/base_use_case/base_use_case_tow.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/params/type_def.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/repositories/renew_license_repository.dart';

class RenewLicenseAppUseCase
    extends BaseUseCase<RenewLicenseResult, RenewLicenseParam> {
  final RenewLicenseRepository _renewLicenseRepository;

  RenewLicenseAppUseCase(this._renewLicenseRepository);
  @override
  Future<Either<Failure, RenewLicenseResult>> call(
    RenewLicenseParam params,
  ) async {
    return await _renewLicenseRepository.createRenewLicense(
      licenseParam: params,
    );
  }
}
