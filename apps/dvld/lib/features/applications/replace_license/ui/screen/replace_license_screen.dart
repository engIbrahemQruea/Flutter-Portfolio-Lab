import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/replace_license_info.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/replacement_type_selector.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/save_close_button_renew_license_widget.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReplaceLicenseScreen extends StatelessWidget {
  const ReplaceLicenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final replaceCubit = context.read<ReplaceLicenseCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Replace Lost or Damaged License',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              BlocSelector<
                ReplaceLicenseCubit,
                ReplaceLicenseCubitState,
                bool
              >(
                selector: (state) {
                  if (state is ReplaceLicenseCubitSuccess) {
                    return state.filterWidgetEnable;
                  }
                  return true;
                },
                builder: (context, filterEnabled) {
                  return DriverLicenseInfoWithFilterSelector(
                    filterEnabled: filterEnabled,
                    onLicenseSelected: (value) {
                      replaceCubit.initReplaceLicense(oldLicenseId: value);
                    },
                  );
                },
              ),
              BlocSelector<
                ReplaceLicenseCubit,
                ReplaceLicenseCubitState,
                IssueReason?
              >(
                selector: (state) => switch (state) {
                  ReplaceLicenseCubitLoaded(:final selectedReason) =>
                    selectedReason,
                  ReplaceLicenseCubitNotLoaded(:final selectedReason) =>
                    selectedReason,
                  _ => null,
                },
                builder: (context, selectedReason) {
                  if (selectedReason == null) {
                    return const SizedBox.shrink();
                  }
                  return ReplacementTypeSelector(
                    selected: selectedReason,
                    onChanged: replaceCubit.changeReason,
                  );
                },
              ),
              verticalSpace(5),
              const ReplaceLicenseInfo(),
              const SaveCloseButtonReplaceLicenseWidget(),
            ],
          ),
        ),
      ),
    );
  }
}