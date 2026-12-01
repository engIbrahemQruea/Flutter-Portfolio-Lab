import 'package:dvld/core/error/error_handler.dart';
import 'package:sqflite/sqflite.dart' show DatabaseException;

abstract final class DatabaseErrorMapper {
  static DataException map(Object error, {String? fallbackMessage}) {
    if (error is DataException) return error;

    if (error is DatabaseException) {
      final rawMessage = error.toString().toLowerCase();

      if (error.isUniqueConstraintError() ||
          rawMessage.contains('unique constraint')) {
        return const DuplicateRecordException(
          'Record already exists and violates a unique constraint.',
        );
      }

      if (rawMessage.contains('foreign key constraint') ||
          rawMessage.contains('sqlite_constraint_foreignkey')) {
        return const ForeignKeyConstraintException(
          'Cannot complete operation because linked records exist.',
        );
      }

      return DatabaseQueryException(
        fallbackMessage ?? 'Database operation failed.',
        code: error.getResultCode()?.toString(),
        cause: error,
      );
    }

    return DatabaseQueryException(
      fallbackMessage ?? 'Unexpected database error occurred.',
      cause: error,
    );
  }
}
