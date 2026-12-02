import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConfirmPassTextFormField extends StatelessWidget {
  const ConfirmPassTextFormField({super.key, required this.controller});

  final TextEditingController controller;

  static const double _fieldWidth = 250;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddUpdateUserFormCubit>();

    return BlocBuilder<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
      buildWhen: (previous, current) =>
          previous.confirmPassword != current.confirmPassword ||
          previous.password != current.password,
      builder: (context, state) {
        return SizedBox(
          width: _fieldWidth,
          child: AppTextField(
            label: 'Confirm Password',
            hintText: 'Enter Confirm Password',
            controller: controller,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.visiblePassword,
            autofillHints: const [AutofillHints.newPassword],
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            isChecking: state.confirmPassword.isChecking,
            isValid: state.confirmPassword.isValid,
            onChanged: cubit.onChangeConfirmPassword,
            validator: (_) => state.confirmPassword.error,
          ),
        );
      },
    );
  }
}
