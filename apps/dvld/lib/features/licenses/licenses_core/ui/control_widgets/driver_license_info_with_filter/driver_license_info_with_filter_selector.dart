import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info/driver_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/logic/driver_license_info_with_filter_cubit/driver_license_info_with_filter_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/widgets/driver_license_info_with_filter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DriverLicenseInfoWithFilterSelector extends StatelessWidget {
  const DriverLicenseInfoWithFilterSelector({
    super.key,
    this.filterEnabled = true,
    this.onLicenseSelected,
  });

  final bool filterEnabled;
  final ValueChanged<int>? onLicenseSelected;

  static const double _placeholderHeight = 280;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocConsumer<
      DriverLicenseInfoWithFilterCubit,
      DriverLicenseInfoWithFilterCubitState
    >(
      listener: (context, state) {
        if (state is DriverLicenseInfoWithFilterCubitLoaded) {
          onLicenseSelected?.call(state.licenseId);
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IgnorePointer(
              ignoring: !filterEnabled,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: filterEnabled ? 1.0 : 0.5,
                child: const DriverLicenseInfoWithFilter(),
              ),
            ),
            const SizedBox(height: 16),
            switch (state) {
              DriverLicenseInfoWithFilterCubitLoaded(
                :final licenseInfoDetails,
              ) =>
                DriverLicenseInfo(licenseDetails: licenseInfoDetails),
              DriverLicenseInfoWithFilterCubitFailure(:final errorMessage) =>
                SizedBox(
                  height: _placeholderHeight,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                            errorMessage,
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
                ),
              DriverLicenseInfoWithFilterCubitLoading() => SizedBox(
                height: _placeholderHeight,
                child: Center(
                  child: CircularProgressIndicator(color: colorScheme.primary),
                ),
              ),
              _ => SizedBox(
                width: double.infinity,
                height: _placeholderHeight,
                child: Center(
                  child: Text(
                    'Search for a license ID first!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
            },
          ],
        );
      },
    );
  }
}
