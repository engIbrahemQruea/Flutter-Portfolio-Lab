import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_name_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late GetUserInfoByUserNameUseCase useCase;
  late UserEntity user;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = GetUserInfoByUserNameUseCase(mockRepo);
    user = const UserEntity(personID: 1, userName: 'u', password: 'p', isActive: true);
  });

  group('GetUserInfoByUserNameUseCase', () {
    test('success', () async {
      when(() => mockRepo.getUserInfoByUserName(userName: 'u'))
          .thenAnswer((_) async => Right<Failure, UserEntity?>(user));
      final result = await useCase('u');
      expect(result, Right<Failure, UserEntity?>(user));
      verify(() => mockRepo.getUserInfoByUserName(userName: 'u')).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('null', () async {
      when(() => mockRepo.getUserInfoByUserName(userName: 'u'))
          .thenAnswer((_) async => const Right<Failure, UserEntity?>(null));
      final result = await useCase('u');
      expect(result, const Right<Failure, UserEntity?>(null));
      verify(() => mockRepo.getUserInfoByUserName(userName: 'u')).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getUserInfoByUserName(userName: 'u'))
          .thenAnswer((_) async => const Left<Failure, UserEntity?>(failure));
      final result = await useCase('u');
      expect(result, const Left<Failure, UserEntity?>(failure));
      verify(() => mockRepo.getUserInfoByUserName(userName: 'u')).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
