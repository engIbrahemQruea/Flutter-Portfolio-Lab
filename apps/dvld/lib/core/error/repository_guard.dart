import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';

extension DataExceptionMapper on DataException {
  Failure toFailure() {
    return switch (this) {
      DuplicateRecordException(:final message) => DuplicateEntryFailure(
        message,
      ),
      ForeignKeyConstraintException(:final message) => LinkedRecordFailure(
        message,
      ),
      RecordNotFoundException(:final message) => NotFoundFailure(message),
      DatabaseQueryException(:final message) => LocalDatabaseFailure(message),
    };
  }
}

abstract final class RepositoryGuard {
  static Failure mapError(Object error) {
    if (error is DataException) {
      return error.toFailure();
    }
    return const UnexpectedFailure();
  }

  static Future<Either<Failure, T>> run<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Right(result);
    } catch (error) {
      return Left(mapError(error));
    }
  }
}
