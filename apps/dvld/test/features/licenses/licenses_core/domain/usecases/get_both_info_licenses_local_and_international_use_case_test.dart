import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/domain/usecases/get_driver_international_licenses_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/read_entity/local_license_history_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/get_both_info_licenses_local_and_international_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/get_driver_local_licenses_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDriverLocalLicensesUseCase extends Mock
    implements GetDriverLocalLicensesUseCase {}

class MockGetDriverInternationalLicensesUseCase extends Mock
    implements GetDriverInternationalLicensesUseCase {}

void main() {
  late MockGetDriverLocalLicensesUseCase mockLocalLicenses;
  late MockGetDriverInternationalLicensesUseCase mockInternationalLicenses;
  late GetBothInfoLicensesLocalAndInternationalUseCase useCase;

  late LocalLicenseHistoryEntity localLicenseEntity;
  late InternationalLicenseEntity internationalLicenseEntity;

  setUp(() {
    mockLocalLicenses = MockGetDriverLocalLicensesUseCase();
    mockInternationalLicenses = MockGetDriverInternationalLicensesUseCase();
    useCase = GetBothInfoLicensesLocalAndInternationalUseCase(
      mockLocalLicenses,
      mockInternationalLicenses,
    );

    localLicenseEntity = LocalLicenseHistoryEntity(
      licenseEntity: LicenseEntity(
        licenseID: 1,
        applicationId: 10,
        driverId: 5,
        licenseClass: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        paidFees: 100.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 1,
      ),
      className: 'Class A',
    );

    internationalLicenseEntity = InternationalLicenseEntity(
      internationalLicenseId: 1,
      applicationId: 20,
      driverId: 5,
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      issuedUsingLocalLicenseId: 1,
      createdByUserID: 1,
    );
  });

  group('GetBothInfoLicensesLocalAndInternationalUseCase', () {
    test('success - both lists have data', () async {
      when(() => mockLocalLicenses.call(driverId: 5)).thenAnswer(
        (_) async => Right<Failure, List<LocalLicenseHistoryEntity>>([
          localLicenseEntity,
        ]),
      );
      when(() => mockInternationalLicenses.call(5)).thenAnswer(
        (_) async => Right<Failure, List<InternationalLicenseEntity>>([
          internationalLicenseEntity,
        ]),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final data = result.fold((_) => null, (e) => e)!;
      expect(data.localLicenses.length, equals(1));
      expect(data.internationalLicenses.length, equals(1));
      verify(() => mockLocalLicenses.call(driverId: 5)).called(1);
      verify(() => mockInternationalLicenses.call(5)).called(1);
      verifyNoMoreInteractions(mockLocalLicenses);
      verifyNoMoreInteractions(mockInternationalLicenses);
    });

    test('success - only local licenses', () async {
      when(() => mockLocalLicenses.call(driverId: 5)).thenAnswer(
        (_) async => Right<Failure, List<LocalLicenseHistoryEntity>>([
          localLicenseEntity,
        ]),
      );
      when(() => mockInternationalLicenses.call(5)).thenAnswer(
        (_) async => const Right<Failure, List<InternationalLicenseEntity>>([]),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final data = result.fold((_) => null, (e) => e)!;
      expect(data.localLicenses.length, equals(1));
      expect(data.internationalLicenses, isEmpty);
    });

    test('success - only international licenses', () async {
      when(() => mockLocalLicenses.call(driverId: 5)).thenAnswer(
        (_) async => const Right<Failure, List<LocalLicenseHistoryEntity>>([]),
      );
      when(() => mockInternationalLicenses.call(5)).thenAnswer(
        (_) async => Right<Failure, List<InternationalLicenseEntity>>([
          internationalLicenseEntity,
        ]),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final data = result.fold((_) => null, (e) => e)!;
      expect(data.localLicenses, isEmpty);
      expect(data.internationalLicenses.length, equals(1));
    });

    test('failure - both use cases fail', () async {
      when(() => mockLocalLicenses.call(driverId: 5)).thenAnswer(
        (_) async => const Left<Failure, List<LocalLicenseHistoryEntity>>(
          LocalDatabaseFailure('Local error'),
        ),
      );
      when(() => mockInternationalLicenses.call(5)).thenAnswer(
        (_) async => const Left<Failure, List<InternationalLicenseEntity>>(
          LocalDatabaseFailure('International error'),
        ),
      );

      final result = await useCase(driverId: 5);

      expect(result.isLeft(), isTrue);
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<LocalDatabaseFailure>());
      expect(
        (failure as LocalDatabaseFailure).message,
        anyOf(equals('Local error'), equals('International error')),
      );
      verify(() => mockLocalLicenses.call(driverId: 5)).called(1);
      verify(() => mockInternationalLicenses.call(5)).called(1);
      verifyNoMoreInteractions(mockLocalLicenses);
      verifyNoMoreInteractions(mockInternationalLicenses);
    });

    test('failure - local fails, international succeeds - returns Right with international only', () async {
      when(() => mockLocalLicenses.call(driverId: 5)).thenAnswer(
        (_) async => const Left<Failure, List<LocalLicenseHistoryEntity>>(
          LocalDatabaseFailure('Local error'),
        ),
      );
      when(() => mockInternationalLicenses.call(5)).thenAnswer(
        (_) async => Right<Failure, List<InternationalLicenseEntity>>([
          internationalLicenseEntity,
        ]),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final data = result.fold((_) => null, (e) => e)!;
      expect(data.localLicenses, isEmpty);
      expect(data.internationalLicenses.length, equals(1));
      verify(() => mockLocalLicenses.call(driverId: 5)).called(1);
      verify(() => mockInternationalLicenses.call(5)).called(1);
      verifyNoMoreInteractions(mockLocalLicenses);
      verifyNoMoreInteractions(mockInternationalLicenses);
    });

    test('failure - local succeeds, international fails - returns Right with local only', () async {
      when(() => mockLocalLicenses.call(driverId: 5)).thenAnswer(
        (_) async => Right<Failure, List<LocalLicenseHistoryEntity>>([
          localLicenseEntity,
        ]),
      );
      when(() => mockInternationalLicenses.call(5)).thenAnswer(
        (_) async => const Left<Failure, List<InternationalLicenseEntity>>(
          LocalDatabaseFailure('International error'),
        ),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final data = result.fold((_) => null, (e) => e)!;
      expect(data.localLicenses.length, equals(1));
      expect(data.internationalLicenses, isEmpty);
      verify(() => mockLocalLicenses.call(driverId: 5)).called(1);
      verify(() => mockInternationalLicenses.call(5)).called(1);
      verifyNoMoreInteractions(mockLocalLicenses);
      verifyNoMoreInteractions(mockInternationalLicenses);
    });
  });
}