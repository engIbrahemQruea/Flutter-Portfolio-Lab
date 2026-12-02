import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreatedByTextFieldWidget extends StatelessWidget {
  const CreatedByTextFieldWidget({
    super.key,
    required this.createdByController,
  });

  final TextEditingController createdByController;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AddUpdateLocalDrLiApplicationScreenCubit,
      AddUpdateLocalDrLiApplicationScreenCubitState
    >(
      buildWhen: (previous, current) =>
          previous.createdByUser != current.createdByUser ||
          previous.userEntity != current.userEntity ||
          previous.isAddMode != current.isAddMode,
      builder: (context, state) {
        return AppTextField(
          label: 'Created By User',
          hintText: 'N/A',
          isReadOnly: true,
          prefixIcon: Icons.person_outline,
          controller: createdByController,
        );
      },
    );
  }
}
