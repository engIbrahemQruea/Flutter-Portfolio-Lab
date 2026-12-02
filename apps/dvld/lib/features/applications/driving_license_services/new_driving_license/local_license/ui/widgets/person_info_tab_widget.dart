import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/next_button_widget.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/person_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonInfoTabWidget extends StatelessWidget {
  const PersonInfoTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final appCubit = context.read<AddUpdateLocalDrLiApplicationScreenCubit>();
    final isFilterEnabled = context.select(
      (AddUpdateLocalDrLiApplicationScreenCubit cubit) =>
          cubit.state.isEditMode,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PersonSelector(
            isFilterDisabled: isFilterEnabled,
            onPersonSelected: (person) {
              final personId = person?.personId;
              if (personId != null) {
                appCubit.onPersonSelected(personID: personId);
              }
            },
          ),
          verticalSpace(8),
          const NextButtonWidget(),
          verticalSpace(20),
        ],
      ),
    );
  }
}
