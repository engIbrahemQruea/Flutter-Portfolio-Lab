import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart'; // عدّل المسار حسب مكان RepositoryGuard
import 'package:dvld/core/helpers/shared_pref_helper.dart';
import 'package:dvld/features/login/data/datasources/login_local_data_source.dart';
import 'package:dvld/features/login/data/model/login_model.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:dvld/features/login/domain/login_repository/login_repository.dart';

class LoginRepositoryImpl extends LoginRepository {
  LoginRepositoryImpl(
    this._loginLocalDataSource,
    this._sharedPrefHelper,
  );

  final LoginLocalDataSource _loginLocalDataSource;
  final SharedPrefHelper _sharedPrefHelper;

  @override
  Future<Either<Failure, LoginEntity>> login({
    required String userName,
    required String password,
  }) {
    return RepositoryGuard.run(() async {
      final result = await _loginLocalDataSource.login(
        userName: userName,
        password: password,
      );
      return result.mapToEntity();
    });
  }

  @override
  Future<void> setDataSharedPref({
    required String key,
    required LoginEntity loginEntity,
  }) async {
    final modelUser = LoginModel.fromEntity(loginEntity);
    await _sharedPrefHelper.setData(key, modelUser.toMap());
  }

  @override
  Future<LoginEntity?> getStoredCredentials({required String key}) async {
    final data = _sharedPrefHelper.getObject(key);
    if (data == null) return null;
    return LoginModel.fromMap(data).mapToEntity();
  }

  @override
  Future<void> forgetDataSharedPref({required String key}) async {
    await _sharedPrefHelper.removeData(key);
  }
}