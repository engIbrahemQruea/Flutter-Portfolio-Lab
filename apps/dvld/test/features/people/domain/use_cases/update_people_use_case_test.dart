import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/update_people_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late UpdatePeopleUseCase useCase;
  late PeopleEntity person;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    useCase = UpdatePeopleUseCase(mockPeopleRepos);
    person = const PeopleEntity(
      personId: 1,
      nationalNo: '123456789',
      firstName: 'Ahmed',
      secondName: 'Mohammed',
      lastName: 'Saleh',
      dateOfBirth: '2000-01-01',
      gender: 1,
      address: 'Ibb',
      phone: '777123456',
      nationalityCountryId: 1,
    );
  });

  group('UpdatePeopleUseCase', () {
    test('success', () async {
      when(() => mockPeopleRepos.updatePeople(peopleEntity: person))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase(person);
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockPeopleRepos.updatePeople(peopleEntity: person)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockPeopleRepos.updatePeople(peopleEntity: person))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase(person);
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockPeopleRepos.updatePeople(peopleEntity: person)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
