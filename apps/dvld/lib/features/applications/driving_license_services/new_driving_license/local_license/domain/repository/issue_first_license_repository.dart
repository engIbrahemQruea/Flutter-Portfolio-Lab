import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';

abstract class IssueFirstLicenseRepository {
  Future<Either<Failure, int>> issueFirstLicense({
    required int localDLApplicationId,
     String? notes,
    required int createdByUserId,
  });
}
