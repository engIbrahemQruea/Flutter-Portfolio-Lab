import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_item_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/get_local_application_menu_permissions_use_case.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/usecases/is_license_exist_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockIsLicenseExist extends Mock implements IsLicenseExistUseCase {}

void main() {
  late MockIsLicenseExist mockIsLicenseExist;
  late GetLocalApplicationMenuPermissionsUseCase useCase;

  setUp(() {
    mockIsLicenseExist = MockIsLicenseExist();
    useCase = GetLocalApplicationMenuPermissionsUseCase(mockIsLicenseExist);
  });

  group('GetLocalApplicationMenuPermissionsUseCase', () {
    test('success', () async {
      when(() => mockIsLicenseExist(localDrLApp: 1))
          .thenAnswer((_) async => const Right<Failure, bool>(false));
      final item = LocalDrivingLicenseApplicationListItemEntity(
        localDrLiAppViewId: 1,
        className: 'c',
        nationalNo: 'n',
        fullName: 'f',
        applicationDate: DateTime(2024,1,1),
        passedTestCount: 0,
        status: 'New',
        personId: 1,
      );
      final result = await useCase(localDLAppItemEntity: item);
      expect(result.canEdit, true);
      verify(() => mockIsLicenseExist(localDrLApp: 1)).called(1);
    });
  });
}
