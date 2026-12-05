import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/replace_license/data/data_sources/replace_license_data_source.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/param/type_def.dart';
import 'package:dvld/features/applications/replace_license/domain/repositories/replace_license_repository.dart';

class ReplaceLicenseRepositoryImpl implements ReplaceLicenseRepository {
  const ReplaceLicenseRepositoryImpl(this._dataSource);

  final ReplaceLicenseDataSource _dataSource;

  @override
  Future<Either<Failure, ReplaceLicenseResult>> createReplaceLicense({
    required ReplaceLicenseParam licenseParam,
  }) {
    return RepositoryGuard.run(() async {
      return _dataSource.createReplaceLicense(
        replaceLicenseParam: licenseParam,
      );
    });
  }
}
