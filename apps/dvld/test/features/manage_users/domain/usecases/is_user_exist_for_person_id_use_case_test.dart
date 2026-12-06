import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/is_user_exist_for_person_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository mockRepo;
  late IsUserExistForPersonIdUseCase useCase;

  setUp(() {
    mockRepo = MockUserRepository();
    useCase = IsUserExistForPersonIdUseCase(mockRepo);
  });

  group('IsUserExistForPersonIdUseCase', () {
    test('true', () async {
      when(() => mockRepo.isUserExistForPersonID(personID: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepo.isUserExistForPersonID(personID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('false', () async {
      when(() => mockRepo.isUserExistForPersonID(personID: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(false));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(false));
      verify(() => mockRepo.isUserExistForPersonID(personID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.isUserExistForPersonID(personID: 1))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepo.isUserExistForPersonID(personID: 1)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
