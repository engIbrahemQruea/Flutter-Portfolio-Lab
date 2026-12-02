import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/next_button.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/person_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonInfoTab extends StatelessWidget {
  const PersonInfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isEditMode = context.select(
      (AddUpdateUserFormCubit cubit) => cubit.state.isEditMode,
    );
    final cubit = context.read<AddUpdateUserFormCubit>();

    return SingleChildScrollView(
      key: const PageStorageKey<String>('person_info_tab_scroll'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PersonSelector(
            isFilterDisabled: isEditMode,
            onPersonSelected: (person) {
              final personId = person?.personId;
              if (personId != null && context.mounted) {
                cubit.onPersonSelected(personID: personId);
              }
            },
          ),
          verticalSpace(8),
          const NextButton(),
          verticalSpace(16),
        ],
      ),
    );
  }
}
