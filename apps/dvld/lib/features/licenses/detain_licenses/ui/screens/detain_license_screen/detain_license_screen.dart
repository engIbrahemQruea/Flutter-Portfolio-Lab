import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/logic/detain_license_cubit/detain_license_cubit.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/widgets/detain_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetainLicenseScreen extends StatelessWidget {
  const DetainLicenseScreen({super.key});

  bool _shouldRebuild(DetainLicenseCubitState state) {
    return state is DetainLicenseCubitProcessing ||
        state is DetainLicenseCubitSuccess ||
        state is DetainLicenseCubitLoaded ||
        state is DetainLicenseCubitFailure;
  }

  @override
  Widget build(BuildContext context) {
    final detainCubit = context.read<DetainLicenseCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detain License',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocConsumer<DetainLicenseCubit, DetainLicenseCubitState>(
          listenWhen: (previous, current) => previous != current,
          buildWhen: (previous, current) =>
              previous != current && _shouldRebuild(current),
          listener: (context, state) {
            switch (state) {
              case DetainLicenseCubitLoaded(:final errorMessage):
                if (errorMessage != null && errorMessage.isNotEmpty) {
                  AppDialogs.dismiss(context);
                  AppDialogs.showWarning(
                    context: context,
                    title: 'Warning',
                    buttonText: 'OK',
                    message: errorMessage,
                  );
                }
              case DetainLicenseCubitSuccess():
                AppDialogs.dismiss(context);
                AppDialogs.showSuccess(
                  context: context,
                  title: 'Success',
                  buttonText: 'OK',
                  message: 'License detained successfully',
                );
              case DetainLicenseCubitFailure(:final errorMessage):
                AppDialogs.dismiss(context);
                AppDialogs.showFailure(
                  context: context,
                  title: 'Error',
                  buttonText: 'OK',
                  message: errorMessage ?? 'Failed to detain license.',
                );
              default:
                break;
            }
          },
          builder: (context, state) {
            final isProcessing = state is DetainLicenseCubitProcessing;
            final isSuccess = state is DetainLicenseCubitSuccess;

            return PopScope(
              canPop: !isProcessing,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    DriverLicenseInfoWithFilterSelector(
                      filterEnabled: !isSuccess && !isProcessing,
                      onLicenseSelected: (value) {
                        detainCubit.onLicenseSelected(licenseId: value);
                      },
                    ),
                    const DetainLicenseInfo(),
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