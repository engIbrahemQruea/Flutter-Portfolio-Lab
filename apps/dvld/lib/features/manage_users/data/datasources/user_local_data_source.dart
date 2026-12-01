import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/features/manage_users/data/datasources/user_table.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:sqflite/sqflite.dart';

class UserLocalDataSource {
  UserLocalDataSource(this.appDatabase);

  final AppDatabase appDatabase;

  Future<T> _guard<T>(
    Future<T> Function() action, {
    required String fallbackMessage,
  }) async {
    try {
      return await action();
    } catch (error) {
      throw DatabaseErrorMapper.map(error, fallbackMessage: fallbackMessage);
    }
  }

  Future<List<UserModel>> getAllUsers() {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final userMaps = await db.query(UserTable.tableName, distinct: true);
        return userMaps.map(UserModel.fromMap).toList();
      },
      fallbackMessage: 'Failed to load Users list.',
    );
  }

  Future<UserModel?> getUserInfoById({required int userID}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          UserTable.tableName,
          where: '${UserTable.colUserId} = ?',
          whereArgs: [userID],
          limit: 1,
        );
        final first = result.firstOrNull;
        return first == null ? null : UserModel.fromMap(first);
      },
      fallbackMessage: 'Failed to load User Info.',
    );
  }

  Future<UserModel?> getUserInfoByPersonID({required int personID}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          UserTable.tableName,
          where: '${UserTable.colPersonId} = ?',
          whereArgs: [personID],
          limit: 1,
        );
        final first = result.firstOrNull;
        return first == null ? null : UserModel.fromMap(first);
      },
      fallbackMessage: 'Failed to load User Info by Person ID.',
    );
  }

  Future<UserModel?> getUserInfoByUserName({required String userName}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          UserTable.tableName,
          where: '${UserTable.colUserName} = ?',
          whereArgs: [userName],
          limit: 1,
        );
        final first = result.firstOrNull;
        return first == null ? null : UserModel.fromMap(first);
      },
      fallbackMessage: 'Failed to load User Info by UserName.',
    );
  }

  Future<UserModel?> getUserInfoByPassword({required String password}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.query(
          UserTable.tableName,
          where: '${UserTable.colPassword} = ?',
          whereArgs: [password],
          limit: 1,
        );
        final first = result.firstOrNull;
        return first == null ? null : UserModel.fromMap(first);
      },
      fallbackMessage: 'Failed to load User Info by Password.',
    );
  }

  Future<bool> isUserExistForPersonID({required int personID}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final result = await db.rawQuery(
          'SELECT EXISTS(SELECT 1 FROM ${UserTable.tableName} WHERE ${UserTable.colPersonId} = ?)',
          [personID],
        );
        return Sqflite.firstIntValue(result) == 1;
      },
      fallbackMessage: 'Failed to check if user exists for Person ID.',
    );
  }

  Future<UserModel?> addNewUser({required Map<String, dynamic> userMap}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final id = await db.insert(
          UserTable.tableName,
          userMap,
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
        return getUserInfoById(userID: id);
      },
      fallbackMessage: 'Failed to add new User.',
    );
  }

  Future<UserModel?> updateUser({required Map<String, dynamic> userMap}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final id = userMap[UserTable.colUserId];
        if (id is! int) return null;

        final rowsAffected = await db.update(
          UserTable.tableName,
          userMap,
          where: '${UserTable.colUserId} = ?',
          whereArgs: [id],
        );
        if (rowsAffected == 0) return null;

        return getUserInfoById(userID: id);
      },
      fallbackMessage: 'Failed to update User.',
    );
  }

  Future<bool> changeUserPassword({required UserModel userModel}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final id = userModel.userID;
        if (id == null) return false;

        final rowsAffected = await db.update(
          UserTable.tableName,
          userModel.toMap(),
          where: '${UserTable.colUserId} = ?',
          whereArgs: [id],
        );
        return rowsAffected == 1;
      },
      fallbackMessage: 'Failed to change User password.',
    );
  }

  Future<bool> deleteUser({required int userID}) {
    return _guard(
      () async {
        final db = await appDatabase.database;
        final rowsAffected = await db.delete(
          UserTable.tableName,
          where: '${UserTable.colUserId} = ?',
          whereArgs: [userID],
        );
        return rowsAffected == 1;
      },
      fallbackMessage: 'Failed to delete User.',
    );
  }
}