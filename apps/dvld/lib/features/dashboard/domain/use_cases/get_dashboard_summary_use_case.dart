import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:dvld/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardSummaryUseCase {
  GetDashboardSummaryUseCase(this._repository);

  final DashboardRepository _repository;

  Future<Either<Failure, DashboardSummaryEntity>> call() async {
    return await _repository.getDashboardSummary();
  }
}
