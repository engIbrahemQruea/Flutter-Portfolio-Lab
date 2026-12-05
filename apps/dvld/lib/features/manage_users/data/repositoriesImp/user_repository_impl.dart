import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart'; // عدّل المسار حسب مكان RepositoryGuard
import 'package:dvld/features/manage_users/data/datasources/user_local_data_source.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._userLocalDataSource);

  final UserLocalDataSource _userLocalDataSource;

  @override
  Future<Either<Failure, List<UserEntity>>> getAllUsers() {
    return RepositoryGuard.run(() async {
      final users = await _userLocalDataSource.getAllUsers();
      return users.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> getUserInfoByPersonID({
    required int personID,
  }) {
    return RepositoryGuard.run(() async {
      final userInfo = await _userLocalDataSource.getUserInfoByPersonID(
        personID: personID,
      );
      return userInfo?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> getUserInfoByUserID({
    required int userID,
  }) {
    return RepositoryGuard.run(() async {
      final userInfo = await _userLocalDataSource.getUserInfoById(
        userID: userID,
      );
      return userInfo?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> getUserInfoByUserName({
    required String userName,
  }) {
    return RepositoryGuard.run(() async {
      final userInfo = await _userLocalDataSource.getUserInfoByUserName(
        userName: userName,
      );
      return userInfo?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> getUserInfoByPassword({
    required String password,
  }) {
    return RepositoryGuard.run(() async {
      final userInfo = await _userLocalDataSource.getUserInfoByPassword(
        password: password,
      );
      return userInfo?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> isUserExistForPersonID({
    required int personID,
  }) {
    return RepositoryGuard.run(() async {
      return _userLocalDataSource.isUserExistForPersonID(personID: personID);
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> addNewUser({
    required UserEntity userEntity,
  }) {
    return RepositoryGuard.run(() async {
      final userMap = UserModel.fromEntity(userEntity).toMap();
      final newUser = await _userLocalDataSource.addNewUser(userMap: userMap);
      return newUser?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> updateUser({
    required UserEntity userEntity,
  }) {
    return RepositoryGuard.run(() async {
      final userMap = UserModel.fromEntity(userEntity).toMap();
      final updatedUser = await _userLocalDataSource.updateUser(
        userMap: userMap,
      );
      return updatedUser?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> changeUserPassword({
    required UserEntity userEntity,
  }) {
    return RepositoryGuard.run(() async {
      final userModel = UserModel.fromEntity(userEntity);
      final result = await _userLocalDataSource.changeUserPassword(
        userModel: userModel,
      );

      if (!result) {
        throw const RecordNotFoundException(
          'User not found to change password.',
        );
      }

      return true;
    });
  }

  @override
  Future<Either<Failure, bool>> deleteUser({required int userID}) {
    return RepositoryGuard.run(() async {
      final result = await _userLocalDataSource.deleteUser(userID: userID);

      if (!result) {
        throw const RecordNotFoundException(
          'User not found to delete in database.',
        );
      }

      return true;
    });
  }
}
