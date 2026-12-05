import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart'; // عدّل المسار حسب مكان RepositoryGuard
import 'package:dvld/features/drivers/data/data_sources/drivers_local_data_source.dart';
import 'package:dvld/features/drivers/data/models/driver_model.dart';
import 'package:dvld/features/drivers/domain/entities/drivers_entity.dart';
import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:dvld/features/drivers/domain/repositories/drivers_repository.dart';

class DriversRepositoryImpl implements DriversRepository {
  const DriversRepositoryImpl(this._localDataSource);

  final DriversLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, int>> addNewDriver({
    required DriversEntity driverEntity,
  }) {
    return RepositoryGuard.run(() {
      final model = DriverModel.fromEntity(driverEntity);
      return _localDataSource.addNewDriver(driverModel: model);
    });
  }

  @override
  Future<Either<Failure, List<DriversItemEntity>>> fetchAllDrivers() {
    return RepositoryGuard.run(() async {
      final models = await _localDataSource.fetchAllDrivers();
      return models.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, DriversEntity>> fetchDriverInfoById({
    required int driverId,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _localDataSource.fetchDriverInfoById(
        driverId: driverId,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, DriversEntity>> fetchDriverInfoByPersonId({
    required int personId,
  }) {
    return RepositoryGuard.run(() async {
      final model = await _localDataSource.fetchDriverInfoByPersonId(
        personId: personId,
      );
      return model.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> updateDriver({
    required DriversEntity driverEntity,
  }) {
    return RepositoryGuard.run(() {
      final model = DriverModel.fromEntity(driverEntity);
      return _localDataSource.updateDriver(driverModel: model);
    });
  }
}
