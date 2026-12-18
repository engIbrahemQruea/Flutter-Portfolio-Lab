import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_national_no_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late GetInfoByNationalNoUseCase useCase;
  late PeopleEntity person;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    useCase = GetInfoByNationalNoUseCase(mockPeopleRepos);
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

  group('GetInfoByNationalNoUseCase', () {
    test('success', () async {
      when(() => mockPeopleRepos.getInfoByNationalNo(nationalNo: '123456789'))
          .thenAnswer((_) async => Right<Failure, PeopleEntity?>(person));
      final result = await useCase('123456789');
      expect(result, Right<Failure, PeopleEntity?>(person));
      verify(() => mockPeopleRepos.getInfoByNationalNo(nationalNo: '123456789')).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('null', () async {
      when(() => mockPeopleRepos.getInfoByNationalNo(nationalNo: '123456789'))
          .thenAnswer((_) async => const Right<Failure, PeopleEntity?>(null));
      final result = await useCase('123456789');
      expect(result, const Right<Failure, PeopleEntity?>(null));
      verify(() => mockPeopleRepos.getInfoByNationalNo(nationalNo: '123456789')).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('failure', () async {
      const failure = NotFoundFailure();
      when(() => mockPeopleRepos.getInfoByNationalNo(nationalNo: '123456789'))
          .thenAnswer((_) async => const Left<Failure, PeopleEntity?>(failure));
      final result = await useCase('123456789');
      expect(result, const Left<Failure, PeopleEntity?>(failure));
      verify(() => mockPeopleRepos.getInfoByNationalNo(nationalNo: '123456789')).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
