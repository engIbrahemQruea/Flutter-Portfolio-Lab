import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/helper_list_local_dr_li_app/local_application_filter_type.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/logic/local_driving_license_applications_list_screen_cubit/local_driving_license_applications_list_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/widgets/local_driving_license_application_filter/search_text_field_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class LocalDrivingLicenseApplicationFilter extends StatelessWidget {
  const LocalDrivingLicenseApplicationFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context
        .read<LocalDrivingLicenseApplicationsListScreenCubit>();

    final entries = LocalApplicationFilterType.values
        .map(
          (option) => DropdownMenuEntry<LocalApplicationFilterType>(
            value: option,
            label: option.label,
          ),
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 720;

        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                Text(
                  'Filter By:',
                  style: AppTextStyles.labelLarge(context).copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                SizedBox(
                  width: isCompact ? 180 : 210,
                  child: DropdownMenuFormField<LocalApplicationFilterType>(
                    initialSelection: LocalApplicationFilterType.none,
                    textStyle: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: colorScheme.onSurface),
                    dropdownMenuEntries: entries,
                    inputDecorationTheme: InputDecorationTheme(
                      isDense: true,
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    onSelected: (newOption) {
                      if (newOption != null) {
                        cubit.onFilterTypeSelected(newOption);
                      }
                    },
                  ),
                ),
                SizedBox(
                  width: isCompact ? constraints.maxWidth - 20 : 260,
                  child: const SearchTextField(),
                ),
              ],
            ),
            AppButton.icon(
              label: 'Add New',
              icon: Icon(Icons.add, size: 20, color: colorScheme.onPrimary),
              onPressed: () async {
                final result = await context.pushNamed<bool>(
                  DRoutes.addUpdateLocalDrLiApplicationsScreen,
                );
                if (result == true && context.mounted) {
                  await cubit.getAllLocalDrivingLicenseApplications();
                }
              },
            ),
          ],
        );
      },
    );
  }
}
