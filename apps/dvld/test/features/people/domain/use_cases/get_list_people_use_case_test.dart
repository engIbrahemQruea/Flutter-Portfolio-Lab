import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_list_people_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late GetListPeopleUseCase getListPeopleUseCase;
  late List<PeopleEntity> peopleList;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    getListPeopleUseCase = GetListPeopleUseCase(mockPeopleRepos);

    peopleList = const [
      PeopleEntity(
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
      ),
      PeopleEntity(
        personId: 2,
        nationalNo: '987654321',
        firstName: 'Fatima',
        secondName: 'Hassan',
        lastName: 'Ali',
        dateOfBirth: '1995-05-05',
        gender: 2,
        address: 'Sanaa',
        phone: '771234567',
        nationalityCountryId: 1,
      ),
    ];
  });

  group('GetListPeopleUseCase', () {
    test('should return list of people on success', () async {
      // Arrange
      when(
        () => mockPeopleRepos.getListPeople(),
      ).thenAnswer((_) async => Right<Failure, List<PeopleEntity>>(peopleList));

      // Act
      final result = await getListPeopleUseCase();

      // Assert
      expect(result, Right<Failure, List<PeopleEntity>>(peopleList));

      verify(() => mockPeopleRepos.getListPeople()).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('should return empty list on success', () async {
      // Arrange
      when(
        () => mockPeopleRepos.getListPeople(),
      ).thenAnswer((_) async => const Right<Failure, List<PeopleEntity>>([]));

      // Act
      final result = await getListPeopleUseCase();

      // Assert
      expect(result, const Right<Failure, List<PeopleEntity>>([]));

      verify(() => mockPeopleRepos.getListPeople()).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('should return failure when getting list fails', () async {
      // Arrange
      const failure = LocalDatabaseFailure();

      when(() => mockPeopleRepos.getListPeople()).thenAnswer(
        (_) async => const Left<Failure, List<PeopleEntity>>(failure),
      );

      // Act
      final result = await getListPeopleUseCase();

      // Assert
      expect(result, const Left<Failure, List<PeopleEntity>>(failure));

      verify(() => mockPeopleRepos.getListPeople()).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
