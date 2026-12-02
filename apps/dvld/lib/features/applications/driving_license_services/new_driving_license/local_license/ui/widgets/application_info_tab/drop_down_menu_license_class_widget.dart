import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DropdownMenuLicenseClassWidget extends StatelessWidget {
  const DropdownMenuLicenseClassWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final appCubit = context.read<AddUpdateLocalDrLiApplicationScreenCubit>();

    return BlocConsumer<
      AddUpdateLocalDrLiApplicationScreenCubit,
      AddUpdateLocalDrLiApplicationScreenCubitState
    >(
      listenWhen: (previous, current) =>
          previous.licenseClassStatus != current.licenseClassStatus ||
          previous.errorMessageLicenseClass != current.errorMessageLicenseClass,
      buildWhen: (previous, current) =>
          previous.licenseClassStatus != current.licenseClassStatus ||
          previous.licenseClasses != current.licenseClasses ||
          previous.selectedLicenseClassId != current.selectedLicenseClassId,
      listener: (context, state) {
        if (state.licenseClassStatus.isFailure) {
          AppDialogs.dismiss(context);
          AppDialogs.showFailure(
            context: context,
            title: 'Error',
            buttonText: 'Try Again',
            message:
                state.errorMessageLicenseClass ??
                'Failed to load license classes.',
          );
        }
      },
      builder: (context, state) {
        final status = state.licenseClassStatus;

        if (status.isLoading) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          );
        }

        if (status.isFailure) {
          return Text(
            state.errorMessageLicenseClass ?? 'Failed to load license classes.',
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: colorScheme.error),
          );
        }

        if (status.isSuccess && state.licenseClasses.isEmpty) {
          return Text(
            'No license classes available.',
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: colorScheme.onSurfaceVariant),
          );
        }

        if (status.isSuccess) {
          final entries = state.licenseClasses
              .map(
                (licenseClass) => DropdownMenuEntry<int>(
                  value: licenseClass.licenseClassId!,
                  label: licenseClass.className,
                ),
              )
              .toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              return DropdownMenuFormField<int>(
                width: constraints.maxWidth,
                initialSelection: state.selectedLicenseClassId,
                label: Text(
                  'License Class',
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: colorScheme.onSurfaceVariant),
                ),
                hintText: 'Select License Class',
                textStyle: AppTextStyles.bodyLarge(
                  context,
                ).copyWith(color: colorScheme.onSurface),
                dropdownMenuEntries: entries,
                inputDecorationTheme: InputDecorationTheme(
                  filled: true,
                  fillColor: colorScheme.surfaceContainerLow,
                  hintStyle: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: colorScheme.onSurfaceVariant),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colorScheme.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                onSelected: (value) {
                  if (value != null) {
                    appCubit.onSelectedLicenseClassId(valueIndex: value);
                  }
                },
              );
            },
          );
        }

        return Text(
          'No Data Loaded',
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: colorScheme.onSurfaceVariant),
        );
      },
    );
  }
}
