import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/new_international_license_screen/logic/new_international_license_cubit/new_international_license_cubit.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/new_international_license_screen/widgets/new_international_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewInternationalLicenseScreen extends StatelessWidget {
  const NewInternationalLicenseScreen({super.key});

  bool _isUiRelevantState(NewInternationalLicenseCubitState state) {
    return state is NewInternationalLicenseCubitSuccess ||
        state is NewInternationalLicenseCubitProcessing ||
        state is NewInternationalLicenseCubitLoaded ||
        state is NewInternationalLicenseCubitFailure ||
        state is NewInternationalLicenseCubitLoading;
  }

  @override
  Widget build(BuildContext context) {
    final licenseCubit = context.read<NewInternationalLicenseCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'New International License',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            BlocConsumer<
              NewInternationalLicenseCubit,
              NewInternationalLicenseCubitState
            >(
              listenWhen: (previous, current) => previous != current,
              buildWhen: (previous, current) =>
                  previous != current && _isUiRelevantState(current),
              listener: (context, state) {
                switch (state) {
                  case NewInternationalLicenseCubitLoading():
                    AppDialogs.showLoading(context: context);
                  case NewInternationalLicenseCubitLoaded(:final message):
                    AppDialogs.dismiss(context);
                    if (message != null && message.isNotEmpty) {
                      AppDialogs.showWarning(
                        context: context,
                        title: 'Warning',
                        buttonText: 'OK',
                        message: message,
                      );
                    }
                  case NewInternationalLicenseCubitFailure(:final message):
                    AppDialogs.dismiss(context);
                    AppDialogs.showFailure(
                      context: context,
                      title: 'Failure',
                      buttonText: 'OK',
                      message: message,
                    );
                  case NewInternationalLicenseCubitSuccess():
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
                final isSuccess = state is NewInternationalLicenseCubitSuccess;
                final isProcessing =
                    state is NewInternationalLicenseCubitProcessing;

                return PopScope(
                  canPop: !isProcessing,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DriverLicenseInfoWithFilterSelector(
                          filterEnabled: !isSuccess && !isProcessing,
                          onLicenseSelected: (value) {
                            licenseCubit.onSelectedLicenseID(licenseId: value);
                          },
                        ),
                        const SizedBox(height: 16),
                        const NewInternationalLicenseInfo(),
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
