import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/delete_people_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late DeletePeopleUseCase useCase;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    useCase = DeletePeopleUseCase(mockPeopleRepos);
  });

  group('DeletePeopleUseCase', () {
    test('success', () async {
      when(() => mockPeopleRepos.deletePeople(personID: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(1);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockPeopleRepos.deletePeople(personID: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('failure', () async {
      const failure = LinkedRecordFailure();
      when(() => mockPeopleRepos.deletePeople(personID: 1))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockPeopleRepos.deletePeople(personID: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
