import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/login/data/model/login_model.dart';
import 'package:dvld/features/manage_users/data/datasources/user_table.dart';

class LoginLocalDataSource {
  LoginLocalDataSource({required this.appDatabase});

  final AppDatabase appDatabase;

  Future<LoginModel> login({
    required String userName,
    required String password,
  }) async {
    try {
      final db = await appDatabase.database;
      final result = await db.query(
        UserTable.tableName,
        where: '${UserTable.colUserName} = ? AND ${UserTable.colPassword} = ?',
        whereArgs: [userName, password],
        limit: 1,
      );

      final firstRow = result.firstOrNull;
      if (firstRow == null) {
        throw const RecordNotFoundException(
          'Invalid UserName/Password. Please Try Again',
        );
      }

      return LoginModel.fromMap(firstRow);
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to verify login credentials.',
      );
    }
  }
}
