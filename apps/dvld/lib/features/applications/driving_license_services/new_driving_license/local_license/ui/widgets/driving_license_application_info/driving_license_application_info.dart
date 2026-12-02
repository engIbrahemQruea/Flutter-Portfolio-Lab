import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/features/applications/applications_core/ui/widgets/application_basic_info/application_basic_info.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/logic/driving_license_application_info_cubit/driving_license_application_info_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/widgets/local_application_info_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DrivingLicenseApplicationInfo extends StatelessWidget {
  const DrivingLicenseApplicationInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      DrivingLicenseApplicationInfoCubit,
      DrivingLicenseApplicationInfoCubitState
    >(
      listenWhen: (previous, current) =>
          previous.drivingLicenseAppInfoStatus !=
          current.drivingLicenseAppInfoStatus,
      buildWhen: (previous, current) =>
          previous.drivingLicenseAppInfoStatus !=
              current.drivingLicenseAppInfoStatus ||
          previous.localDrLiApplicationDetailsReadEntity !=
              current.localDrLiApplicationDetailsReadEntity,
      listener: (context, state) {
        final status = state.drivingLicenseAppInfoStatus;

        if (status.isLoading) {
          AppDialogs.showLoading(
            context: context,
            message: 'Loading, please wait...',
          );
          return;
        }

        AppDialogs.dismiss(context);

        if (status.isFailure) {
          AppDialogs.showFailure(
            context: context,
            title: 'Error',
            buttonText: 'Try Again',
            message:
                state.errorMessage ?? 'Something went wrong, please try again',
          );
          return;
        }

        if (status.isSuccess) {
          final details = state.localDrLiApplicationDetailsReadEntity;
          if (details == null || details.localApplicationEntity == null) {
            AppDialogs.showFailure(
              context: context,
              title: 'Error',
              buttonText: 'Try Again',
              message: 'No application found with this ID, please try again',
            );
          }
        }
      },
      builder: (context, state) {
        final details = state.localDrLiApplicationDetailsReadEntity;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DrivingLicenseApplicationInfoSection(
              licenseClassEntity: details?.licenseClassEntity,
              localDrLiAppEntity: details?.localApplicationEntity,
              passedTestCount: details?.passedTestsCount ?? 0,
            ),
            verticalSpace(10),
            ApplicationBasicInfo(
              applicationType: details?.applicationTypeEntity,
              application: details?.applicationEntity,
              person: details?.personEntity,
              createdByUser: details?.userEntity,
            ),
          ],
        );
      },
    );
  }
}
