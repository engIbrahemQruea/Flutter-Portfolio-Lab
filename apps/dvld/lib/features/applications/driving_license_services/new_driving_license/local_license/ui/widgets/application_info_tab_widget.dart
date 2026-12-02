import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/helepers/add_update_local_driving_license_application_screen_controllers.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/application_info_tab/application_date_text_form_field_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/application_info_tab/application_fees_text_form_field_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/application_info_tab/created_by_text_form_field_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/application_info_tab/drop_down_menu_license_class_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/application_info_tab/local_d_l_applicaions_id_text_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ApplicationInfoTabWidget extends StatelessWidget {
  const ApplicationInfoTabWidget({super.key, required this.controllers});

  final AddUpdateLocalDrivingLicenseApplicationScreenControllers controllers;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAppInfoEnabled = context.select(
      (AddUpdateLocalDrLiApplicationScreenCubit cubit) =>
          cubit.state.isApplicationInfoEnabled,
    );

    return IgnorePointer(
      ignoring: isAppInfoEnabled,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        opacity: isAppInfoEnabled ? 0.5 : 1.0,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
          child: Card(
            elevation: 1,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  Text(
                    'Application Details',
                    style: AppTextStyles.titleMedium(context).copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  LocalDLApplicationIDTextForm(controllers: controllers),
                  ApplicationDateTextFieldWidget(
                    appDateController: controllers.applicationDateController,
                  ),
                  const DropdownMenuLicenseClassWidget(),
                  ApplicationFeesTextFieldWidget(
                    appFeesController: controllers.applicationFeesController,
                  ),
                  CreatedByTextFieldWidget(
                    createdByController: controllers.createdByUserIdController,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
