import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/release_detained_license/ui/logic/release_detained_license_cubit/release_detained_license_cubit.dart';
import 'package:dvld/features/applications/release_detained_license/ui/screen/widgets/release_detained_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReleaseDetainedLicenseScreen extends StatelessWidget {
  const ReleaseDetainedLicenseScreen({super.key, this.licenseId});

  final int? licenseId;

  bool _shouldRebuild(ReleaseDetainedLicenseCubitState state) {
    return state is ReleaseDetainedLicenseCubitLoading ||
        state is ReleaseDetainedLicenseCubitProcessing ||
        state is ReleaseDetainedLicenseCubitSuccess ||
        state is ReleaseDetainedLicenseCubitLoaded ||
        state is ReleaseDetainedLicenseCubitFailure;
  }

  @override
  Widget build(BuildContext context) {
    final releaseCubit = context.read<ReleaseDetainedLicenseCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Release Detained License',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            BlocConsumer<
              ReleaseDetainedLicenseCubit,
              ReleaseDetainedLicenseCubitState
            >(
              listenWhen: (previous, current) => previous != current,
              buildWhen: (previous, current) =>
                  previous != current && _shouldRebuild(current),
              listener: (context, state) {
                switch (state) {
                  case ReleaseDetainedLicenseCubitLoading():
                    AppDialogs.showLoading(context: context);
                  case ReleaseDetainedLicenseCubitLoaded(:final errorMessage):
                    AppDialogs.dismiss(context);
                    if (errorMessage != null && errorMessage.isNotEmpty) {
                      AppDialogs.showWarning(
                        context: context,
                        title: 'Warning',
                        buttonText: 'OK',
                        message: errorMessage,
                      );
                    }
                  case ReleaseDetainedLicenseCubitFailure(:final message):
                    AppDialogs.dismiss(context);
                    AppDialogs.showFailure(
                      context: context,
                      title: 'Error',
                      buttonText: 'OK',
                      message: message,
                    );
                  case ReleaseDetainedLicenseCubitSuccess():
                    AppDialogs.dismiss(context);
                    AppDialogs.showSuccess(
                      context: context,
                      title: 'Success',
                      buttonText: 'OK',
                      message: 'License released successfully',
                    );
                  default:
                    break;
                }
              },
              builder: (context, state) {
                final bool isSuccess =
                    state is ReleaseDetainedLicenseCubitSuccess;
                final bool isProcessing =
                    state is ReleaseDetainedLicenseCubitProcessing;
                final bool isFilterEnabled =
                    !isSuccess && !isProcessing && licenseId == null;

                return PopScope(
                  canPop: !isProcessing,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        DriverLicenseInfoWithFilterSelector(
                          filterEnabled: isFilterEnabled,
                          onLicenseSelected: (value) {
                            releaseCubit.getReleaseDetails(value);
                          },
                        ),
                        const ReleaseDetainedLicenseInfo(),
                      ],
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}
