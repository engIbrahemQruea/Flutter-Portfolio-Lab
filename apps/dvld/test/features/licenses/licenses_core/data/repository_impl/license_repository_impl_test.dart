import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/licenses/licenses_core/data/data_sources/license_local_data_source.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_details_model.dart';
import 'package:dvld/features/licenses/licenses_core/data/models/license_model.dart';
import 'package:dvld/features/licenses/licenses_core/data/repository_impl/license_repository_impl.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseLocalDataSource extends Mock implements LicenseLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(LicenseModel(
      applicationId: 1,
      driverId: 1,
      licenseClass: 1,
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      paidFees: 100.0,
      isActive: true,
      issueReason: IssueReason.firstTime,
      createdByUserId: 1,
    ));
    registerFallbackValue(LicenseDetailsModel(
      licenseID: 1,
      className: 'Class A',
      nationalNo: '123456789',
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      notes: 'Test',
      issueReason: 1,
      driverID: 1,
      fullName: 'Test User',
      gender: 1,
      dateOfBirth: DateTime(2000, 1, 1),
    ));
  });

  late MockLicenseLocalDataSource mockDataSource;
  late LicenseRepositoryImpl repo;

  setUp(() {
    mockDataSource = MockLicenseLocalDataSource();
    repo = LicenseRepositoryImpl(mockDataSource);
  });

  group('LicenseRepositoryImpl', () {
    group('addNewLicense', () {
      test('success - returns inserted ID', () async {
        final entity = LicenseEntity(
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.addNewLicense(licenseModel: any(named: "licenseModel")))
            .thenAnswer((_) async => 1);

        final result = await repo.addNewLicense(licenseEntity: entity);

        expect(result, const Right<Failure, int>(1));
        verify(() => mockDataSource.addNewLicense(licenseModel: any(named: "licenseModel"))).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = LicenseEntity(
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.addNewLicense(licenseModel: any(named: "licenseModel")))
            .thenThrow(DatabaseQueryException('Insert failed'));

        final result = await repo.addNewLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - DuplicateRecordException', () async {
        final entity = LicenseEntity(
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.addNewLicense(licenseModel: any(named: 'licenseModel')))
            .thenThrow(DuplicateRecordException('Duplicate'));

        final result = await repo.addNewLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<DuplicateEntryFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = LicenseEntity(
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.addNewLicense(licenseModel: any(named: 'licenseModel')))
            .thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.addNewLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = LicenseEntity(
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.addNewLicense(licenseModel: any(named: 'licenseModel')))
            .thenThrow(Exception('Unexpected'));

        final result = await repo.addNewLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });

    group('deactivateLicense', () {
      test('success', () async {
        when(() => mockDataSource.deactivateLicense(licenseId: 1))
            .thenAnswer((_) async => true);

        final result = await repo.deactivateLicense(licenseId: 1);

        expect(result, const Right<Failure, bool>(true));
        verify(() => mockDataSource.deactivateLicense(licenseId: 1)).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        when(() => mockDataSource.deactivateLicense(licenseId: 1))
            .thenThrow(DatabaseQueryException('Update failed'));

        final result = await repo.deactivateLicense(licenseId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - unexpected exception', () async {
        when(() => mockDataSource.deactivateLicense(licenseId: 1))
            .thenThrow(Exception('Unexpected'));

        final result = await repo.deactivateLicense(licenseId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });

    group('fetchActiveLicenseIDByPersonId', () {
      test('success', () async {
        when(() => mockDataSource.fetchActiveLicenseIDByPersonId(
              personId: 1,
              licenseClassId: 1,
            ))
            .thenAnswer((_) async => 5);

        final result = await repo.fetchActiveLicenseIDByPersonId(
          personId: 1,
          licenseClassId: 1,
        );

        expect(result, const Right<Failure, int?>(5));
        verify(() => mockDataSource.fetchActiveLicenseIDByPersonId(
              personId: 1,
              licenseClassId: 1,
            )).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.fetchActiveLicenseIDByPersonId(
              personId: 1,
              licenseClassId: 1,
            ))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.fetchActiveLicenseIDByPersonId(
          personId: 1,
          licenseClassId: 1,
        );

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('fetchAllLicenses', () {
      test('success', () async {
        final model1 = LicenseModel(
          licenseID: 1,
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model2 = LicenseModel(
          licenseID: 2,
          applicationId: 2,
          driverId: 2,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );

        when(() => mockDataSource.fetchAllLicenses())
            .thenAnswer((_) async => [model1, model2]);

        final result = await repo.fetchAllLicenses();

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <LicenseEntity>[], (e) => e);
        expect(entities.length, equals(2));
        expect(entities[0].licenseID, equals(1));
        expect(entities[1].licenseID, equals(2));
        verify(() => mockDataSource.fetchAllLicenses()).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('success - empty list', () async {
        when(() => mockDataSource.fetchAllLicenses())
            .thenAnswer((_) async => []);

        final result = await repo.fetchAllLicenses();

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <LicenseEntity>[], (e) => e);
        expect(entities, isEmpty);
        verify(() => mockDataSource.fetchAllLicenses()).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.fetchAllLicenses())
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.fetchAllLicenses();

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('fetchDriverLicenseInfoByDriverId', () {
      test('success', () async {
        when(() => mockDataSource.fetchDriverLicenseInfoByDriverId(driverId: 1))
            .thenAnswer((_) async => [LicenseModel(
              licenseID: 1,
              applicationId: 1,
              driverId: 1,
              licenseClass: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              paidFees: 100.0,
              isActive: true,
              issueReason: IssueReason.firstTime,
              createdByUserId: 1,
            )]);

        final result = await repo.fetchDriverLicenseInfoByDriverId(driverId: 1);

        expect(result.isRight(), isTrue);
        final entities = result.fold((_) => <LicenseEntity>[], (e) => e);
        expect(entities.length, equals(1));
        expect(entities[0].licenseID, equals(1));
        verify(() => mockDataSource.fetchDriverLicenseInfoByDriverId(driverId: 1)).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.fetchDriverLicenseInfoByDriverId(driverId: 1))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.fetchDriverLicenseInfoByDriverId(driverId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('fetchLicenseInfoById', () {
      test('success', () async {
        when(() => mockDataSource.fetchLicenseInfoById(licenseId: 1))
            .thenAnswer((_) async => LicenseModel(
              licenseID: 1,
              applicationId: 1,
              driverId: 1,
              licenseClass: 1,
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              paidFees: 100.0,
              isActive: true,
              issueReason: IssueReason.firstTime,
              createdByUserId: 1,
            ));

        final result = await repo.fetchLicenseInfoById(licenseId: 1);

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.licenseID, equals(1));
        verify(() => mockDataSource.fetchLicenseInfoById(licenseId: 1)).called(1);
      });

      test('failure - RecordNotFoundException', () async {
        when(() => mockDataSource.fetchLicenseInfoById(licenseId: 1))
            .thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.fetchLicenseInfoById(licenseId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });

      test('failure - DatabaseQueryException', () async {
        when(() => mockDataSource.fetchLicenseInfoById(licenseId: 1))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.fetchLicenseInfoById(licenseId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('fetchLicenseIdByLocalAppId', () {
      test('success', () async {
        when(() => mockDataSource.fetchLicenseIdByLocalAppId(1))
            .thenAnswer((_) async => 5);

        final result = await repo.fetchLicenseIdByLocalAppId(localDLAppId: 1);

        expect(result, const Right<Failure, int?>(5));
        verify(() => mockDataSource.fetchLicenseIdByLocalAppId(1)).called(1);
      });

      test('failure', () async {
        when(() => mockDataSource.fetchLicenseIdByLocalAppId(1))
            .thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.fetchLicenseIdByLocalAppId(localDLAppId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });
    });

    group('fetchLicenseDetailsInfoById', () {
      test('success', () async {
        when(() => mockDataSource.fetchLicenseDetailsInfoById(licenseId: 1))
            .thenAnswer((_) async => LicenseDetailsModel(
              licenseID: 1,
              className: 'Class A',
              nationalNo: '123456789',
              issueDate: DateTime(2024, 1, 1),
              expirationDate: DateTime(2034, 1, 1),
              isActive: true,
              notes: 'Test notes',
              issueReason: 1,
              driverID: 1,
              fullName: 'John Doe',
              gender: 1,
              dateOfBirth: DateTime(2000, 1, 1),
              imagePath: '/path/to/image.jpg',
            ));

        final result = await repo.fetchLicenseDetailsInfoById(licenseId: 1);

        expect(result.isRight(), isTrue);
        final entity = result.fold((_) => null, (e) => e)!;
        expect(entity.licenseID, equals(1));
        expect(entity.className, equals('Class A'));
        expect(entity.nationalNo, equals('123456789'));
        verify(() => mockDataSource.fetchLicenseDetailsInfoById(licenseId: 1)).called(1);
      });

      test('failure - RecordNotFoundException', () async {
        when(() => mockDataSource.fetchLicenseDetailsInfoById(licenseId: 1))
            .thenThrow(RecordNotFoundException('Not found'));

        final result = await repo.fetchLicenseDetailsInfoById(licenseId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
      });

      test('failure - DatabaseQueryException', () async {
        when(() => mockDataSource.fetchLicenseDetailsInfoById(licenseId: 1))
            .thenThrow(DatabaseQueryException('Query failed'));

        final result = await repo.fetchLicenseDetailsInfoById(licenseId: 1);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });
    });

    group('updateLicense', () {
      test('success', () async {
        final entity = LicenseEntity(
          licenseID: 1,
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.updateLicense(licenseModel: any(named: 'licenseModel')))
            .thenAnswer((_) async => true);

        final result = await repo.updateLicense(licenseEntity: entity);

        expect(result, const Right<Failure, bool>(true));
        verify(() => mockDataSource.updateLicense(licenseModel: any(named: 'licenseModel'))).called(1);
        verifyNoMoreInteractions(mockDataSource);
      });

      test('failure - DatabaseQueryException', () async {
        final entity = LicenseEntity(
          licenseID: 1,
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.updateLicense(licenseModel: any(named: 'licenseModel')))
            .thenThrow(DatabaseQueryException('Update failed'));

        final result = await repo.updateLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      });

      test('failure - ForeignKeyConstraintException', () async {
        final entity = LicenseEntity(
          licenseID: 1,
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.updateLicense(licenseModel: any(named: 'licenseModel')))
            .thenThrow(ForeignKeyConstraintException('FK violation'));

        final result = await repo.updateLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<LinkedRecordFailure>());
      });

      test('failure - unexpected exception', () async {
        final entity = LicenseEntity(
          licenseID: 1,
          applicationId: 1,
          driverId: 1,
          licenseClass: 1,
          issueDate: DateTime(2024, 1, 1),
          expirationDate: DateTime(2034, 1, 1),
          paidFees: 100.0,
          isActive: true,
          issueReason: IssueReason.firstTime,
          createdByUserId: 1,
        );
        final model = LicenseModel.fromEntity(entity);

        when(() => mockDataSource.updateLicense(licenseModel: any(named: 'licenseModel')))
            .thenThrow(Exception('Unexpected'));

        final result = await repo.updateLicense(licenseEntity: entity);

        expect(result.isLeft(), isTrue);
        expect(result.fold((f) => f, (_) => null), isA<UnexpectedFailure>());
      });
    });
  });
}





