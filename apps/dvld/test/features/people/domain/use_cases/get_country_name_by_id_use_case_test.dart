import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleRepos extends Mock implements PeopleRepos {}

void main() {
  late MockPeopleRepos mockPeopleRepos;
  late GetCountryNameByIdUseCase useCase;

  setUp(() {
    mockPeopleRepos = MockPeopleRepos();
    useCase = GetCountryNameByIdUseCase(mockPeopleRepos);
  });

  group('GetCountryNameByIdUseCase', () {
    test('success', () async {
      when(() => mockPeopleRepos.getCountryNameById(countryId: 1))
          .thenAnswer((_) async => const Right<Failure, String?>('Yemen'));
      final result = await useCase(1);
      expect(result, const Right<Failure, String?>('Yemen'));
      verify(() => mockPeopleRepos.getCountryNameById(countryId: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('null result', () async {
      when(() => mockPeopleRepos.getCountryNameById(countryId: 1))
          .thenAnswer((_) async => const Right<Failure, String?>(null));
      final result = await useCase(1);
      expect(result, const Right<Failure, String?>(null));
      verify(() => mockPeopleRepos.getCountryNameById(countryId: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockPeopleRepos.getCountryNameById(countryId: 1))
          .thenAnswer((_) async => const Left<Failure, String?>(failure));
      final result = await useCase(1);
      expect(result, const Left<Failure, String?>(failure));
      verify(() => mockPeopleRepos.getCountryNameById(countryId: 1)).called(1);
      verifyNoMoreInteractions(mockPeopleRepos);
    });
  });
}
