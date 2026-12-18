import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late GetInfoByIdUseCase getInfoByIdUseCase;
  late PeopleEntity person;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    getInfoByIdUseCase = GetInfoByIdUseCase(mockPeopleRepos);

    person = const PeopleEntity(
      personId: 1,
      nationalNo: '123456789',
      firstName: 'Ahmed',
      secondName: 'Mohammed',
      thirdName: 'Ali',
      lastName: 'Saleh',
      dateOfBirth: '2000-01-01',
      gender: 1,
      address: 'Ibb',
      phone: '777123456',
      email: 'ahmed@example.com',
      nationalityCountryId: 1,
    );
  });

  group('GetInfoByIdUseCase', () {
    test('should return person when found', () async {
      // Arrange
      when(
        () => mockPeopleRepos.getInfoPeopleById(personID: person.personId!),
      ).thenAnswer((_) async => Right<Failure, PeopleEntity?>(person));

      // Act
      final result = await getInfoByIdUseCase(person.personId);

      // Assert
      expect(result, Right<Failure, PeopleEntity?>(person));

      verify(
        () => mockPeopleRepos.getInfoPeopleById(personID: person.personId!),
      ).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('should return null when person does not exist', () async {
      // Arrange
      when(
        () => mockPeopleRepos.getInfoPeopleById(personID: person.personId!),
      ).thenAnswer((_) async => const Right<Failure, PeopleEntity?>(null));

      // Act
      final result = await getInfoByIdUseCase(person.personId);

      // Assert
      expect(result, const Right<Failure, PeopleEntity?>(null));

      verify(
        () => mockPeopleRepos.getInfoPeopleById(personID: person.personId!),
      ).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('should return failure when getting person info fails', () async {
      // Arrange
      const failure = NotFoundFailure();

      when(
        () => mockPeopleRepos.getInfoPeopleById(personID: person.personId!),
      ).thenAnswer((_) async => const Left<Failure, PeopleEntity?>(failure));

      // Act
      final result = await getInfoByIdUseCase(person.personId);

      // Assert
      expect(result, const Left<Failure, PeopleEntity?>(failure));

      verify(
        () => mockPeopleRepos.getInfoPeopleById(personID: person.personId!),
      ).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
