import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/licenses/international_license/ui/control_widgets_international_license/driver_international_license_info/driver_international_license_info.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/show_international_license_info_screen/logic/cubit/show_international_license_info_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShowInternationalLicenseInfoScreen extends StatelessWidget {
  const ShowInternationalLicenseInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'International License Info',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<
                ShowInternationalLicenseInfoCubit,
                ShowInternationalLicenseInfoCubitState
              >(
                builder: (context, state) {
                  return switch (state) {
                    ShowInternationalLicenseInfoCubitLoading() => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator.adaptive(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    ShowInternationalLicenseInfoCubitLoaded(
                      :final internationalLicenseDetailsReadEntity,
                    ) =>
                      DriverInternationalLicenseInfo(
                        internationalLicenseDetails:
                            internationalLicenseDetailsReadEntity,
                      ),
                    ShowInternationalLicenseInfoCubitFailure(:final message) =>
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 32,
                          horizontal: 16,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 36,
                                color: semantic.error,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                message,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium(context)
                                    .copyWith(
                                      color: semantic.error,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    _ => const SizedBox.shrink(),
                  };
                },
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton.icon(
                  label: 'Close',
                  icon: Icon(Icons.close, color: semantic.error, size: 22),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
