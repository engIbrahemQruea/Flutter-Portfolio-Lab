import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/driver_licenses_history_control.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/logic/driver_licenses_history_control_cubit/driver_licenses_history_control_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/ui/license_history_screen/ui/logic/cubit/person_license_history_screen_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/person_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonLicenseHistoryContent extends StatefulWidget {
  const PersonLicenseHistoryContent({super.key, required this.personID});

  final int? personID;

  @override
  State<PersonLicenseHistoryContent> createState() =>
      _PersonLicenseHistoryContentState();
}

class _PersonLicenseHistoryContentState
    extends State<PersonLicenseHistoryContent> {
  @override
  void initState() {
    super.initState();
    final initialPersonId = widget.personID;
    if (initialPersonId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<PersonSelectorCubit>().loadInfoPersonByPersonID(
          personID: initialPersonId,
        );
        context.read<DriverLicensesHistoryControlCubit>().loadInfoByPersonId(
          personId: initialPersonId,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final isFilterEnabled = widget.personID == null;
    final historyCubit = context.read<PersonLicenseHistoryScreenCubit>();
    final licensesCubit = context.read<DriverLicensesHistoryControlCubit>();

    return BlocListener<
      PersonLicenseHistoryScreenCubit,
      PersonLicenseHistoryScreenCubitState
    >(
      listener: (context, state) {
        switch (state) {
          case PersonNoSelectedLicenseHistoryScreenCubit():
            licensesCubit.clearState();
          case PersonSelectedLicenseHistoryScreenCubit(:final personId):
            licensesCubit.loadInfoByPersonId(personId: personId);
          default:
            break;
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PersonSelector(
            isFilterDisabled: !isFilterEnabled,
            onPersonSelected: (value) {
              final selectedPersonId = value?.personId;
              if (selectedPersonId != null) {
                historyCubit.onPersonSelected(selectedPersonId);
              }
            },
          ),
          const SizedBox(height: 15),
          const DriverLicensesHistoryControl(),
          const SizedBox(height: 15),

          AppButton.icon(
            label: 'Close',
            icon: Icon(Icons.close, size: 20, color: semantic.error),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
