import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/licenses/international_license/data/data_sources/international_licenses_local_data_sources.dart';
import 'package:dvld/features/licenses/international_license/data/models/international_license_model.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/param/international_license_issue_result.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/param/issue_international_license_param.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';

class InternationalLicenseRepositoryImpl
    implements InternationalLicenseRepository {
  InternationalLicenseRepositoryImpl(this._internationalLicenseLocalDataSource);

  final InternationalLicensesLocalDataSource
  _internationalLicenseLocalDataSource;

  @override
  Future<Either<Failure, int>> addNewInternationalLicense({
    required InternationalLicenseEntity internationalLicenseEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = InternationalLicenseModel.fromEntity(
        internationalLicenseEntity,
      );
      return _internationalLicenseLocalDataSource.addNewInternationalLicense(
        internationalLicenseModel: model,
      );
    });
  }

  @override
  Future<Either<Failure, int?>> getActiveInternationalLicenseIDByDriverID({
    required int driverId,
  }) {
    return RepositoryGuard.run(() async {
      return _internationalLicenseLocalDataSource
          .getActiveInternationalLicenseIDByDriverID(driverId: driverId);
    });
  }

  @override
  Future<Either<Failure, List<InternationalLicenseEntity>>>
  getAllInternationalLicenses() {
    return RepositoryGuard.run(() async {
      final models = await _internationalLicenseLocalDataSource
          .getAllInternationalLicenses();
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<InternationalLicenseEntity>>>
  getDriverInternationalLicenses({required int driverId}) {
    return RepositoryGuard.run(() async {
      final models = await _internationalLicenseLocalDataSource
          .getDriverInternationalLicenses(driverId: driverId);
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, InternationalLicenseEntity>>
  getInternationalLicenseInfoById({required int internationalLicenseId}) {
    return RepositoryGuard.run(() async {
      final model = await _internationalLicenseLocalDataSource
          .getInternationalLicenseInfoById(
            internationalLicenseId: internationalLicenseId,
          );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> updateInternationalLicense({
    required InternationalLicenseEntity internationalLicenseEntity,
  }) {
    return RepositoryGuard.run(() async {
      final model = InternationalLicenseModel.fromEntity(
        internationalLicenseEntity,
      );
      return _internationalLicenseLocalDataSource.updateInternationalLicense(
        internationalLicenseModel: model,
      );
    });
  }

  @override
  Future<Either<Failure, IssueInternationalLicenseResult>>
  issueInternationalLicense({
    required IssueInternationalLicenseParam param,
  }) {
    return RepositoryGuard.run(() async {
      return _internationalLicenseLocalDataSource.issueInternationalLicense(
        param: param,
      );
    });
  }
}