import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info/driver_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/ui/show_license_info_screen/logic/show_license_info_cubit/show_license_info_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocBuilderDriverLicenseInfo extends StatelessWidget {
  const BlocBuilderDriverLicenseInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocBuilder<ShowLicenseInfoCubit, ShowLicenseInfoCubitState>(
      builder: (context, state) {
        return switch (state) {
          ShowLicenseInfoCubitLoading() => Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
          ),
          ShowLicenseInfoCubitFailure(:final message) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 36, color: semantic.error),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: semantic.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ShowLicenseInfoCubitLoaded(:final licenseDetailsEntity) =>
            DriverLicenseInfo(licenseDetails: licenseDetailsEntity),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}
