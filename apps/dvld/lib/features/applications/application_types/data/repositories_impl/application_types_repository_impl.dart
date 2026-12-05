import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/applications/application_types/data/index_data_application_type.dart';
import 'package:dvld/features/applications/application_types/domain/index_domain_application_type.dart';

/// Concrete implementation of [ApplicationTypesRepository].
///
/// Add dependencies only when this feature actually needs external I/O
/// or integration points, then register the binding in your DI setup.
class ApplicationTypesRepositoryImpl implements ApplicationTypesRepository {
  const ApplicationTypesRepositoryImpl(this._applicationLocalDataSource);

  final ApplicationTypesLocalDataSource _applicationLocalDataSource;

  @override
  Future<Either<Failure, List<ApplicationTypeEntity>>>
  getAllApplicationTypes() {
    return RepositoryGuard.run(() async {
      final appTypeModels = await _applicationLocalDataSource
          .getAllApplicationTypes();
      return appTypeModels.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, ApplicationTypeEntity>> getApplicationTypeInfoByID({
    required int applicationType,
  }) {
    return RepositoryGuard.run(() async {
      final appTypeModel = await _applicationLocalDataSource
          .getApplicationTypeById(applicationTypeId: applicationType);
      return appTypeModel.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, int>> addNewApplicationType({
    required ApplicationTypeEntity applicationEntity,
  }) {
    return RepositoryGuard.run(() {
      final appTypeModelInput = ApplicationTypeModel.fromEntity(
        applicationEntity,
      );
      return _applicationLocalDataSource.addNewApplicationType(
        applicationTypeModel: appTypeModelInput,
      );
    });
  }

  @override
  Future<Either<Failure, bool>> updateApplicationType({
    required ApplicationTypeEntity applicationEntity,
  }) {
    return RepositoryGuard.run(() {
      final appTypeModelInput = ApplicationTypeModel.fromEntity(
        applicationEntity,
      );
      return _applicationLocalDataSource.updateApplicationType(
        applicationTypeModel: appTypeModelInput,
      );
    });
  }
}
