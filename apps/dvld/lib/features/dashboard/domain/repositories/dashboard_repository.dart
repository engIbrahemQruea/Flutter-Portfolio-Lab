import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/dashboard/domain/entities/dashboard_summary_entity.dart';

abstract interface class DashboardRepository {
  Future<Either<Failure, DashboardSummaryEntity>> getDashboardSummary();
}
