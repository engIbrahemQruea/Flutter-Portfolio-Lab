import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_all_users_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late GetAllUsersUseCase useCase;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = GetAllUsersUseCase(mockRepo);
  });

  group('GetAllUsersUseCase', () {
    test('success', () async {
      const list = <UserEntity>[];
      when(() => mockRepo.getAllUsers())
          .thenAnswer((_) async => const Right<Failure, List<UserEntity>>(list));
      final result = await useCase();
      expect(result, const Right<Failure, List<UserEntity>>(list));
      verify(() => mockRepo.getAllUsers()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.getAllUsers())
          .thenAnswer((_) async => const Left<Failure, List<UserEntity>>(failure));
      final result = await useCase();
      expect(result, const Left<Failure, List<UserEntity>>(failure));
      verify(() => mockRepo.getAllUsers()).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
