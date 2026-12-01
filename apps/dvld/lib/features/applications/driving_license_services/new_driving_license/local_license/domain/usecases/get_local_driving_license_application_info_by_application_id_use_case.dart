// import 'package:dartz/dartz.dart';
// import 'package:dvld/core/base_use_case/base_use_case.dart';
// import 'package:dvld/core/error/failure.dart';
// import 'package:dvld/features/applications/applications_core/domain/repositories/applications_repository.dart';
// import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
// import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/repository/local_driving_license_application_repository.dart';

// class GetLocalDrivingLicenseApplicationInfoByApplicationIdUseCase
//     extends BaseUseCase<LocalDrivingLicenseApplicationEntity, int> {
//   GetLocalDrivingLicenseApplicationInfoByApplicationIdUseCase(
//     this._localDrivingLicenseApplicationRepository,
//     this._applicationsRepository,
//   );

//   final LocalDrivingLicenseApplicationRepository
//   _localDrivingLicenseApplicationRepository;

//   final ApplicationsRepository _applicationsRepository;

//   @override
//   Future<Either<Failure, LocalDrivingLicenseApplicationEntity>> call([
//     int? applicationId,
//   ]) async {
//     final resultLocalDrLiApplication =
//         await _localDrivingLicenseApplicationRepository
//             .getLocalDrivingLicenseApplicationInfoByApplicationID(
//               applicationId: applicationId!,
//             );

//     return await resultLocalDrLiApplication.fold(
//       (failure) async => Left(failure),
      
//       (localDrLiAppEntity) async {
//         final resultApplication = await _applicationsRepository
//             .getApplicationInfoByID(applicationId: applicationId);

//         return resultApplication.fold((failure) => Left(failure), (appEntity) {
//           final updated = localDrLiAppEntity.copyWith(
//             applicationEntity: appEntity,
//           );
//           return Right(updated);
//         });
//       },
//     );
//   }
// }
