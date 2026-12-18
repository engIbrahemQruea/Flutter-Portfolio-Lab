import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/change_user_password_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late ChangeUserPasswordUseCase useCase;
  late UserEntity user;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = ChangeUserPasswordUseCase(mockRepo);
    user = const UserEntity(personID: 1, userName: 'u', password: 'p', isActive: true);
  });

  group('ChangeUserPasswordUseCase', () {
    test('success', () async {
      when(() => mockRepo.changeUserPassword(userEntity: user))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(user);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.changeUserPassword(userEntity: user)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.changeUserPassword(userEntity: user))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(user);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.changeUserPassword(userEntity: user)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
