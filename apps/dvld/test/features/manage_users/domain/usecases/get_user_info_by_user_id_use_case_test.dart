import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late GetUserInfoByUserIdUseCase useCase;
  late UserEntity user;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = GetUserInfoByUserIdUseCase(mockRepo);
    user = const UserEntity(personID: 1, userName: 'u', password: 'p', isActive: true);
  });

  group('GetUserInfoByUserIdUseCase', () {
    test('success', () async {
      when(() => mockRepo.getUserInfoByUserID(userID: 1))
          .thenAnswer((_) async => Right<Failure, UserEntity?>(user));
      final result = await useCase(1);
      expect(result, Right<Failure, UserEntity?>(user));
      verify(() => mockRepo.getUserInfoByUserID(userID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('null', () async {
      when(() => mockRepo.getUserInfoByUserID(userID: 1))
          .thenAnswer((_) async => const Right<Failure, UserEntity?>(null));
      final result = await useCase(1);
      expect(result, const Right<Failure, UserEntity?>(null));
      verify(() => mockRepo.getUserInfoByUserID(userID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getUserInfoByUserID(userID: 1))
          .thenAnswer((_) async => const Left<Failure, UserEntity?>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, UserEntity?>(failure));
      verify(() => mockRepo.getUserInfoByUserID(userID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
