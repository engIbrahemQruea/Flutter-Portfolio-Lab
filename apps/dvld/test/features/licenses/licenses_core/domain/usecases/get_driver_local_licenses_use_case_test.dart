import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_license_class_by_license_class_id_use_case.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/read_entity/local_license_history_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/repositories/license_repository.dart';
import 'package:dvld/features/licenses/licenses_core/domain/use_cases/get_driver_local_licenses_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLicenseRepository extends Mock implements LicenseRepository {}

class MockGetLicenseClassByLicenseClassIdUseCase extends Mock
    implements GetLicenseClassByLicenseClassIdUseCase {}

void main() {
  late MockLicenseRepository mockRepo;
  late MockGetLicenseClassByLicenseClassIdUseCase mockGetLicenseClass;
  late GetDriverLocalLicensesUseCase useCase;

  setUpAll(() {
    registerFallbackValue(<LicenseEntity>[]);
    registerFallbackValue(<LicenseClassEntity>[]);
  });

  late LicenseEntity licenseEntity;
  late LicenseClassEntity licenseClassEntity;

  setUp(() {
    mockRepo = MockLicenseRepository();
    mockGetLicenseClass = MockGetLicenseClassByLicenseClassIdUseCase();
    useCase = GetDriverLocalLicensesUseCase(mockRepo, mockGetLicenseClass);

    licenseEntity = LicenseEntity(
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
    );

    licenseClassEntity = LicenseClassEntity(
      licenseClassId: 1,
      className: 'Class A',
      classDescription: 'Description',
      minimumAllowedAge: 18,
      defaultValidityLength: 10,
      classFees: 100,
    );
  });

  group('GetDriverLocalLicensesUseCase', () {
    test('success - multiple licenses', () async {
      when(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).thenAnswer(
        (_) async => Right<Failure, List<LicenseEntity>>([licenseEntity]),
      );
      when(() => mockGetLicenseClass.call(1)).thenAnswer(
        (_) async => Right<Failure, LicenseClassEntity>(licenseClassEntity),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final entities = result.fold(
        (_) => <LocalLicenseHistoryEntity>[],
        (e) => e,
      );
      expect(entities.length, equals(1));
      expect(entities[0].licenseEntity, equals(licenseEntity));
      expect(entities[0].className, equals('Class A'));
      verify(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).called(1);
      verify(() => mockGetLicenseClass.call(1)).called(1);
      verifyNoMoreInteractions(mockRepo);
      verifyNoMoreInteractions(mockGetLicenseClass);
    });

    test('success - empty list', () async {
      when(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).thenAnswer((_) async => const Right<Failure, List<LicenseEntity>>([]));

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final entities = result.fold(
        (_) => <LocalLicenseHistoryEntity>[],
        (e) => e,
      );
      expect(entities, isEmpty);
      verify(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).called(1);
      verifyNever(() => mockGetLicenseClass.call(any()));
    });

    test('failure - repository fails', () async {
      when(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).thenAnswer(
        (_) async =>
            const Left<Failure, List<LicenseEntity>>(LocalDatabaseFailure()),
      );

      final result = await useCase(driverId: 5);

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      verify(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).called(1);
      verifyNever(() => mockGetLicenseClass.call(any()));
    });

    test('failure - getLicenseClass fails', () async {
      when(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).thenAnswer(
        (_) async => Right<Failure, List<LicenseEntity>>([licenseEntity]),
      );
      when(() => mockGetLicenseClass.call(1)).thenAnswer(
        (_) async =>
            const Left<Failure, LicenseClassEntity>(LocalDatabaseFailure()),
      );

      final result = await useCase(driverId: 5);

      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<LocalDatabaseFailure>());
      verify(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).called(1);
      verify(() => mockGetLicenseClass.call(1)).called(1);
    });

    test('failure - license class not found (throws)', () async {
      when(
        () => mockRepo.fetchDriverLicenseInfoByDriverId(driverId: 5),
      ).thenAnswer(
        (_) async => Right<Failure, List<LicenseEntity>>([licenseEntity]),
      );
      when(() => mockGetLicenseClass.call(1)).thenAnswer(
        (_) async => Right<Failure, LicenseClassEntity>(
          LicenseClassEntity(
            licenseClassId: 1,
            className: 'Class A',
            classDescription: 'Description',
            minimumAllowedAge: 18,
            defaultValidityLength: 10,
            classFees: 100,
          ),
        ),
      );

      final result = await useCase(driverId: 5);

      expect(result.isRight(), isTrue);
      final entities = result.fold(
        (_) => <LocalLicenseHistoryEntity>[],
        (e) => e,
      );
      expect(entities.length, equals(1));
      expect(entities[0].className, equals('Class A'));
    });
  });
}
