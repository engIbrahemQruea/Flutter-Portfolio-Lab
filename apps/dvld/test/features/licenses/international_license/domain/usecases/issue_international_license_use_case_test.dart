import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/param/international_license_issue_result.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/param/issue_international_license_param.dart';
import 'package:dvld/features/licenses/international_license/domain/repositories/international_license_repository.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/issue_international_license_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInternationalLicenseRepository extends Mock
    implements InternationalLicenseRepository {}

void main() {
  late MockInternationalLicenseRepository mockRepository;
  late IssueInternationalLicenseUseCase useCase;

  setUp(() {
    mockRepository = MockInternationalLicenseRepository();
    useCase = IssueInternationalLicenseUseCase(mockRepository);
  });

  group('IssueInternationalLicenseUseCase', () {
    test('success - returns issue result', () async {
      final param = (
        licenseID: 1,
        createdUserID: 1,
      );

      const expectedResult = (
        interLocalLicenseID: 1,
        iLApplicationID: 10,
      );

      when(() => mockRepository.issueInternationalLicense(param: param))
          .thenAnswer((_) async => const Right<Failure, IssueInternationalLicenseResult>((
        interLocalLicenseID: 1,
        iLApplicationID: 10,
      )));

      final result = await useCase(param);

      expect(result.isRight(), isTrue);
      final resultData = result.fold((_) => null, (r) => r)!;
      expect(resultData.interLocalLicenseID, equals(1));
      expect(resultData.iLApplicationID, equals(10));
      verify(() => mockRepository.issueInternationalLicense(param: param)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('failure - repository returns failure', () async {
      final param = (
        licenseID: 1,
        createdUserID: 1,
      );

      const failure = LocalDatabaseFailure('Database error');

      when(() => mockRepository.issueInternationalLicense(param: param))
          .thenAnswer((_) async => const Left<Failure, IssueInternationalLicenseResult>(failure));

      final result = await useCase(param);

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), equals(failure));
      verify(() => mockRepository.issueInternationalLicense(param: param)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });
  });
}