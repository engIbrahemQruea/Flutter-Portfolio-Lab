import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/add_people_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// 1. إنشاء Mock للـ Repository
class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late AddPeopleUseCase addPeopleUseCase;
  late PeopleEntity person;

  // 2. تجهيز البيئة قبل كل اختبار
  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    addPeopleUseCase = AddPeopleUseCase(mockPeopleRepos);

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

  group('AddPeopleUseCase', () {
    test(
      'should call addPeople and return true when adding succeeds',
      () async {
        // Arrange
        when(
          () => mockPeopleRepos.addPeople(peopleEntity: person),
        ).thenAnswer((_) async => Right(true));

        // Act
        final result = await addPeopleUseCase(person);

        // Assert
        expect(result, Right(true));

        verify(() => mockPeopleRepos.addPeople(peopleEntity: person)).called(1);

        verifyNoMoreInteractions(mockPeopleRepos);
      },
    );

    test('should return DuplicateEntryFailure when adding fails', () async {
      // Arrange
      const failure = DuplicateEntryFailure();

      when(
        () => mockPeopleRepos.addPeople(peopleEntity: person),
      ).thenAnswer((_) async => const Left<Failure, bool>(failure));

      // Act
      final result = await addPeopleUseCase(person);

      // Assert
      expect(result, const Left<Failure, bool>(failure));

      verify(() => mockPeopleRepos.addPeople(peopleEntity: person)).called(1);

      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
