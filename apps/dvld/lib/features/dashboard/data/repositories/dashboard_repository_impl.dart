import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/dashboard/data/data_sources/dashboard_local_data_source.dart';
import 'package:dvld/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:dvld/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._localDataSource);

  final DashboardLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, DashboardSummaryEntity>> getDashboardSummary() {
    return RepositoryGuard.run(() async {
      final model = await _localDataSource.getDashboardSummary();
      return model.mapToEntity();
    });
  }
}
