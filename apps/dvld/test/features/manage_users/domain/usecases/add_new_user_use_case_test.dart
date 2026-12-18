import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/add_new_user_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late AddNewUserUseCase useCase;
  late UserEntity user;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = AddNewUserUseCase(mockRepo);
    user = const UserEntity(personID: 1, userName: 'u', password: 'p', isActive: true);
  });

  group('AddNewUserUseCase', () {
    test('success', () async {
      when(() => mockRepo.addNewUser(userEntity: user))
          .thenAnswer((_) async => Right<Failure, UserEntity?>(user));
      final result = await useCase(user);
      expect(result, Right<Failure, UserEntity?>(user));
      verify(() => mockRepo.addNewUser(userEntity: user)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.addNewUser(userEntity: user))
          .thenAnswer((_) async => const Left<Failure, UserEntity?>(failure));
      final result = await useCase(user);
      expect(result, const Left<Failure, UserEntity?>(failure));
      verify(() => mockRepo.addNewUser(userEntity: user)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
