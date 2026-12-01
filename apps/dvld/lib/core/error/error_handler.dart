import 'package:equatable/equatable.dart';

/// استثناءات طبقة البيانات (Data Layer)
sealed class DataException implements Exception {
  final String message;
  final String? code;
  final Object? cause;

  const DataException(this.message, {this.code, this.cause});

  @override
  String toString() => code != null
      ? 'DataException($code): $message'
      : 'DataException: $message';
}

class DatabaseQueryException extends DataException {
  const DatabaseQueryException(super.message, {super.code, super.cause});
}

class RecordNotFoundException extends DataException {
  const RecordNotFoundException([
    super.message = 'Record not found in database',
  ]);
}

class DuplicateRecordException extends DataException {
  const DuplicateRecordException([
    super.message = 'Duplicate record violates unique constraint',
  ]);
}

class ForeignKeyConstraintException extends DataException {
  const ForeignKeyConstraintException([
    super.message = 'Record is referenced by other records',
  ]);
}

/// أخطاء طبقة الدومين والعرض (Domain / Presentation Layer)
sealed class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

sealed class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code});
}

sealed class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

class LocalDatabaseFailure extends DatabaseFailure {
  const LocalDatabaseFailure([super.message = 'Database operation failed']);
}

class LinkedRecordFailure extends DatabaseFailure {
  const LinkedRecordFailure([
    super.message =
        'Cannot delete this record because it is linked to other data.',
  ]);
}

class NotFoundFailure extends DatabaseFailure {
  const NotFoundFailure([super.message = 'Requested record was not found.']);
}

class DuplicateEntryFailure extends DatabaseFailure {
  const DuplicateEntryFailure([super.message = 'This record already exists.']);
}

class BusinessRuleFailure extends Failure {
  const BusinessRuleFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to read or write local cache.']);
}

class NoInternetFailure extends ServerFailure {
  const NoInternetFailure([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

class UnauthorizedFailure extends ServerFailure {
  const UnauthorizedFailure([
    super.message = 'Session expired. Please log in again.',
  ]);
}

class InternalServerFailure extends ServerFailure {
  const InternalServerFailure([
    super.message = 'Server error occurred. Please try again later.',
  ]);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}
