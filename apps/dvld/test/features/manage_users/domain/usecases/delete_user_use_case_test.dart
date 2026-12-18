import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/delete_user_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late DeleteUserUseCase useCase;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = DeleteUserUseCase(mockRepo);
  });

  group('DeleteUserUseCase', () {
    test('success', () async {
      when(() => mockRepo.deleteUser(userID: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.deleteUser(userID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.deleteUser(userID: 1))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.deleteUser(userID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
