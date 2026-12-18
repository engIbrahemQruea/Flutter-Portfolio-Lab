import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/issue_first_license_repository.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/issue_first_license_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements IssueFirstLicenseRepository {}

void main() {
  late MockRepo mockRepo;
  late IssueFirstLicenseUseCase useCase;

  setUp(() {
    mockRepo = MockRepo();
    useCase = IssueFirstLicenseUseCase(mockRepo);
  });

  group('IssueFirstLicenseUseCase', () {
    test('success', () async {
      when(() => mockRepo.issueFirstLicense(localDLApplicationId: 1, notes: null, createdByUserId: 2))
          .thenAnswer((_) async => const Right<Failure, int>(5));
      final result = await useCase((localDLApplicationId: 1, notes: null, createdByUserId: 2));
      expect(result, const Right<Failure, int>(5));
      verify(() => mockRepo.issueFirstLicense(localDLApplicationId: 1, notes: null, createdByUserId: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });

    test('failure', () async {
      const failure = LocalDatabaseFailure();
      when(() => mockRepo.issueFirstLicense(localDLApplicationId: 1, notes: null, createdByUserId: 2))
          .thenAnswer((_) async => const Left<Failure, int>(failure));
      final result = await useCase((localDLApplicationId: 1, notes: null, createdByUserId: 2));
      expect(result, const Left<Failure, int>(failure));
      verify(() => mockRepo.issueFirstLicense(localDLApplicationId: 1, notes: null, createdByUserId: 2)).called(1);
      verifyNoMoreInteractions(mockRepo);
    });
  });
}
