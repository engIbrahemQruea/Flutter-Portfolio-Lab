import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_people_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late GetPeopleByIdUseCase useCase;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    useCase = GetPeopleByIdUseCase(mockPeopleRepos);
  });

  group('GetPeopleByIdUseCase', () {
    test('success', () async {
      const list = <PeopleEntity>[];
      when(() => mockPeopleRepos.getPeopleById(personID: 1))
          .thenAnswer((_) async => const Right<Failure, List<PeopleEntity>>(list));
      final result = await useCase(1);
      expect(result, const Right<Failure, List<PeopleEntity>>(list));
      verify(() => mockPeopleRepos.getPeopleById(personID: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockPeopleRepos.getPeopleById(personID: 1))
          .thenAnswer((_) async => const Left<Failure, List<PeopleEntity>>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, List<PeopleEntity>>(failure));
      verify(() => mockPeopleRepos.getPeopleById(personID: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
