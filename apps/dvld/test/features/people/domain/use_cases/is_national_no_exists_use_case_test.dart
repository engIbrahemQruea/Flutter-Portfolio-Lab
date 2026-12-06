import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/is_national_no_exists_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late IsNationalNoExistsUseCase useCase;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    useCase = IsNationalNoExistsUseCase(mockPeopleRepos);
  });

  group('IsNationalNoExistsUseCase', () {
    test('true', () async {
      when(() => mockPeopleRepos.isNationalNoExists(nationalNo: '123'))
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      final result = await useCase('123');
      expect(result, const Right<Failure, bool>(true));
      verify(() => mockPeopleRepos.isNationalNoExists(nationalNo: '123')).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('false', () async {
      when(() => mockPeopleRepos.isNationalNoExists(nationalNo: '123'))
          .thenAnswer((_) async => const Right<Failure, bool>(false));
      final result = await useCase('123');
      expect(result, const Right<Failure, bool>(false));
      verify(() => mockPeopleRepos.isNationalNoExists(nationalNo: '123')).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockPeopleRepos.isNationalNoExists(nationalNo: '123'))
          .thenAnswer((_) async => const Left<Failure, bool>(failure));
      final result = await useCase('123');
      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockPeopleRepos.isNationalNoExists(nationalNo: '123')).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
