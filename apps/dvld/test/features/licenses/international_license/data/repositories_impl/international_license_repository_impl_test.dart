import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/licenses/international_license/data/data_sources/international_licenses_local_data_sources.dart';
import 'package:dvld/features/licenses/international_license/data/models/international_license_model.dart';
import 'package:dvld/features/licenses/international_license/data/repositories_impl/international_license_repository_impl.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockInternationalLicensesLocalDataSource extends Mock
    implements InternationalLicensesLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      InternationalLicenseModel(
        applicationId: 1,
        driverId: 1,
        issuedUsingLocalLicenseId: 1,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        isActive: true,
        createdByUserID: 1,
      ),
    );
    registerFallbackValue((licenseID: 1, createdUserID: 1));
  });

  late MockInternationalLicensesLocalDataSource mockDataSource;
  late InternationalLicenseRepositoryImpl repo;

  setUp(() {
    mockDataSource = MockInternationalLicensesLocalDataSource();
    repo = InternationalLicenseRepositoryImpl(mockDataSource);
  });

  group('InternationalLicenseRepositoryImpl', () {
    group('addNewInternationalLicense', () {
      test('success - returns inserted ID', () async {
        final entity = InternationalLicenseEntity(
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.addNewInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenAnswer((_) async => 1);

        final result = await repo.addNewInternationalLicense(
          internationalLicenseEntity: entity,
        );

        expect(result, const Right<Failure, int>(1));
        verify(
          () => mockDataSource.addNewInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = InternationalLicenseEntity(
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.addNewInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(DatabaseQueryException('Insert failed'));

        final result = await repo.addNewInternationalLicense(
          internationalLicenseEntity: entity,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });

      test('failure - DuplicateRecordException', () async {
        final entity = InternationalLicenseEntity(
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.addNewInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(DuplicateRecordException('Duplicate'));

        final result = await repo.addNewInternationalLicense(
          internationalLicenseEntity: entity,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<DuplicateEntryFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = InternationalLicenseEntity(
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.addNewInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.addNewInternationalLicense(
          internationalLicenseEntity: entity,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = InternationalLicenseEntity(
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.addNewInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(Exception('Unexpected'));

        final result = await repo.addNewInternationalLicense(
          internationalLicenseEntity: entity,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<UnexpectedFailure>());
      });
    });

    group('getActiveInternationalLicenseIDByDriverID', () {
      test('success - returns license ID', () async {
        when(
          () => mockDataSource.getActiveInternationalLicenseIDByDriverID(
            driverId: 1,
          ),
        ).thenAnswer((_) async => 5);

        final result = await repo.getActiveInternationalLicenseIDByDriverID(
          driverId: 1,
        );

        expect(result, const Right<Failure, int?>(5));
        verify(
          () => mockDataSource.getActiveInternationalLicenseIDByDriverID(
            driverId: 1,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('success - returns null when not found', () async {
        when(
          () => mockDataSource.getActiveInternationalLicenseIDByDriverID(
            driverId: 1,
          ),
        ).thenAnswer((_) async => null);

        final result = await repo.getActiveInternationalLicenseIDByDriverID(
          driverId: 1,
        );

        expect(result, const Right<Failure, int?>(null));
        verify(
          () => mockDataSource.getActiveInternationalLicenseIDByDriverID(
            driverId: 1,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        when(
          () => mockDataSource.getActiveInternationalLicenseIDByDriverID(
            driverId: 1,
          ),
        ).thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getActiveInternationalLicenseIDByDriverID(
          driverId: 1,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });
    });

    group('getAllInternationalLicenses', () {
      test('success - returns list of licenses', () async {
        final model1 = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model2 = InternationalLicenseModel(
          internationalLicenseId: 2,
          applicationId: 2,
          driverId: 2,
          issuedUsingLocalLicenseId: 2,
          issueDate: DateTime(2024, 2, 1),
          expirationDate: DateTime(2034, 2, 1),
          isActive: true,
          createdByUserID: 1,
        );

        when(
          () => mockDataSource.getAllInternationalLicenses(),
        ).thenAnswer((_) async => [model1, model2]);

        final result = await repo.getAllInternationalLicenses();

        expect(result.isRight(), isTrue);
        final entities = result.fold(
          (_) => <InternationalLicenseEntity>[],
          (e) => e,
        );
        expect(entities.length, equals(2));
        expect(entities[0].internationalLicenseId, equals(1));
        expect(entities[1].internationalLicenseId, equals(2));
        verify(() => mockDataSource.getAllInternationalLicenses()).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('success - empty list', () async {
        when(
          () => mockDataSource.getAllInternationalLicenses(),
        ).thenAnswer((_) async => []);

        final result = await repo.getAllInternationalLicenses();

        expect(result.isRight(), isTrue);
        final entities = result.fold(
          (_) => <InternationalLicenseEntity>[],
          (e) => e,
        );
        expect(entities, isEmpty);
        verify(() => mockDataSource.getAllInternationalLicenses()).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        when(
          () => mockDataSource.getAllInternationalLicenses(),
        ).thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getAllInternationalLicenses();

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });
    });

    group('getDriverInternationalLicenses', () {
      test('success - returns list of licenses', () async {
        final model = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        when(
          () => mockDataSource.getDriverInternationalLicenses(driverId: 1),
        ).thenAnswer((_) async => [model]);

        final result = await repo.getDriverInternationalLicenses(driverId: 1);

        expect(result.isRight(), isTrue);
        final entities = result.fold(
          (_) => <InternationalLicenseEntity>[],
          (e) => e,
        );
        expect(entities.length, equals(1));
        expect(entities[0].internationalLicenseId, equals(1));
        verify(
          () => mockDataSource.getDriverInternationalLicenses(driverId: 1),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        when(
          () => mockDataSource.getDriverInternationalLicenses(driverId: 1),
        ).thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getDriverInternationalLicenses(driverId: 1);

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });
    });

    group('getInternationalLicenseInfoById', () {
      test('success - returns license', () async {
        final model = InternationalLicenseModel(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        when(
          () => mockDataSource.getInternationalLicenseInfoById(
            internationalLicenseId: 1,
          ),
        ).thenAnswer(
          (_) async => InternationalLicenseModel(
            internationalLicenseId: 1,
            applicationId: 1,
            driverId: 1,
            issuedUsingLocalLicenseId: 1,
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
            isActive: true,
            createdByUserID: 1,
          ),
        );

        final result = await repo.getInternationalLicenseInfoById(
          internationalLicenseId: 1,
        );

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.internationalLicenseId, equals(1));
        verify(
          () => mockDataSource.getInternationalLicenseInfoById(
            internationalLicenseId: 1,
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - RecordNotFoundException', () async {
        when(
          () => mockDataSource.getInternationalLicenseInfoById(
            internationalLicenseId: 1,
          ),
        ).thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.getInternationalLicenseInfoById(
          internationalLicenseId: 1,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<NotFoundFailure>());
      });

      test('failure - DatabaseQueryException', () async {
        when(
          () => mockDataSource.getInternationalLicenseInfoById(
            internationalLicenseId: 1,
          ),
        ).thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.getInternationalLicenseInfoById(
          internationalLicenseId: 1,
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });
    });

    group('updateInternationalLicense', () {
      test('success - returns true', () async {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.updateInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenAnswer((_) async => true);

        final result = await repo.updateInternationalLicense(
          internationalLicenseEntity: entity,
        );

        expect(result, const Right<Failure, bool>(true));
        verify(
          () => mockDataSource.updateInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );
        final model = InternationalLicenseModel.fromEntity(entity);

        when(
          () => mockDataSource.updateInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(DatabaseQueryException('Update failed'));

        final result = await repo.updateInternationalLicense(
          internationalLicenseEntity: InternationalLicenseEntity(
            internationalLicenseId: 1,
            applicationId: 1,
            driverId: 1,
            issuedUsingLocalLicenseId: 1,
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
            isActive: true,
            createdByUserID: 1,
          ),
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        when(
          () => mockDataSource.updateInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.updateInternationalLicense(
          internationalLicenseEntity: InternationalLicenseEntity(
            internationalLicenseId: 1,
            applicationId: 1,
            driverId: 1,
            issuedUsingLocalLicenseId: 1,
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
            isActive: true,
            createdByUserID: 1,
          ),
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = InternationalLicenseEntity(
          internationalLicenseId: 1,
          applicationId: 1,
          driverId: 1,
          issuedUsingLocalLicenseId: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          isActive: true,
          createdByUserID: 1,
        );

        when(
          () => mockDataSource.updateInternationalLicense(
            internationalLicenseModel: any(named: 'internationalLicenseModel'),
          ),
        ).thenThrow(Exception('Unexpected'));

        final result = await repo.updateInternationalLicense(
          internationalLicenseEntity: InternationalLicenseEntity(
            internationalLicenseId: 1,
            applicationId: 1,
            driverId: 1,
            issuedUsingLocalLicenseId: 1,
            issueDate: DateTime(2024, 1, 1),
            expirationDate: DateTime(2034, 1, 1),
            isActive: true,
            createdByUserID: 1,
          ),
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<UnexpectedFailure>());
      });
    });

    group('issueInternationalLicense', () {
      test('success - returns issue result', () async {
        final param = (licenseID: 1, createdUserID: 1);

        when(
          () => mockDataSource.issueInternationalLicense(
            param: (licenseID: 1, createdUserID: 1),
          ),
        ).thenAnswer(
          (_) async => const (interLocalLicenseID: 1, iLApplicationID: 10),
        );

        final result = await repo.issueInternationalLicense(
          param: (licenseID: 1, createdUserID: 1),
        );

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.interLocalLicenseID, equals(1));
        expect(entity.iLApplicationID, equals(10));
        verify(
          () => mockDataSource.issueInternationalLicense(
            param: (licenseID: 1, createdUserID: 1),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final param = (licenseID: 1, createdUserID: 1);

        when(
          () => mockDataSource.issueInternationalLicense(
            param: (licenseID: 1, createdUserID: 1),
          ),
        ).thenThrow(DatabaseQueryException('Insert failed'));

        final result = await repo.issueInternationalLicense(
          param: (licenseID: 1, createdUserID: 1),
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LocalDatabaseFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final param = (licenseID: 1, createdUserID: 1);

        when(
          () => mockDataSource.issueInternationalLicense(
            param: (licenseID: 1, createdUserID: 1),
          ),
        ).thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.issueInternationalLicense(
          param: (licenseID: 1, createdUserID: 1),
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final param = (licenseID: 1, createdUserID: 1);

        when(
          () => mockDataSource.issueInternationalLicense(
            param: (licenseID: 1, createdUserID: 1),
          ),
        ).thenThrow(Exception('Unexpected'));

        final result = await repo.issueInternationalLicense(
          param: (licenseID: 1, createdUserID: 1),
        );

        expect(result.isLeft(), isTrue);
        final failure = result.fold((f) => f, (r) => null);
        expect(failure, isA<UnexpectedFailure>());
      });
    });
  });
}
