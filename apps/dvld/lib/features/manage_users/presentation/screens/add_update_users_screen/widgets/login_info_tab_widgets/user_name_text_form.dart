import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserNameTextFormField extends StatelessWidget {
  const UserNameTextFormField({super.key, required this.controller});

  final TextEditingController controller;

  static const double _fieldWidth = 250;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddUpdateUserFormCubit>();

    return BlocBuilder<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
      buildWhen: (previous, current) =>
          previous.userName != current.userName ||
          previous.isEditMode != current.isEditMode,
      builder: (context, state) {
        return SizedBox(
          width: _fieldWidth,
          child: AppTextField(
            label: 'User Name',
            hintText: 'Enter User Name',
            controller: controller,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            autofillHints: const [AutofillHints.username],
            prefixIcon: Icons.person_outline_outlined,
            isReadOnly: state.isEditMode,
            isChecking: state.userName.isChecking,
            isValid: state.userName.isValid,
            onChanged: cubit.onChangeUserName,
            validator: (_) => state.userName.error,
          ),
        );
      },
    );
  }
}
