import 'package:dartz/dartz.dart';
import 'package:dvld/core/base_use_case/base_use_case_tow.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';

class GetAllUsersUseCase
    extends BaseUseCase<List<UserEntity>, BaseUseCaseNoParams> {
  GetAllUsersUseCase(this._userRepository);

  final UserRepository _userRepository;

  @override
  Future<Either<Failure, List<UserEntity>>> call([
    BaseUseCaseNoParams? params,
  ]) async {
    return await _userRepository.getAllUsers();
  }
}
