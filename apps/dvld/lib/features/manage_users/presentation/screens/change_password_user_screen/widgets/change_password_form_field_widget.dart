import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/manage_users/presentation/logic/change_password_user_screen_cubit/cubit/change_password_user_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordFormFieldWidget extends StatelessWidget {
  const ChangePasswordFormFieldWidget({super.key});

  static const double _fieldWidth = 220;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChangePasswordUserCubit>();

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        BlocBuilder<ChangePasswordUserCubit, ChangePasswordUserCubitState>(
          buildWhen: (previous, current) =>
              previous.currentPassword != current.currentPassword,
          builder: (context, state) {
            return SizedBox(
              width: _fieldWidth,
              child: AppTextField(
                label: 'Current Password',
                hintText: 'Enter Current Password',
                obscureText: true,
                autoFocus: true,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.visiblePassword,
                autofillHints: const [AutofillHints.password],
                prefixIcon: Icons.lock_outline,
                isValid: state.currentPassword.isValid,
                onChanged: (value) =>
                    cubit.onChangedCurrentPassword(currentPassword: value),
                validator: (_) => state.currentPassword.error,
              ),
            );
          },
        ),
        BlocBuilder<ChangePasswordUserCubit, ChangePasswordUserCubitState>(
          buildWhen: (previous, current) =>
              previous.newPassword != current.newPassword,
          builder: (context, state) {
            return SizedBox(
              width: _fieldWidth,
              child: AppTextField(
                label: 'New Password',
                hintText: 'Enter New Password',
                obscureText: true,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.visiblePassword,
                autofillHints: const [AutofillHints.newPassword],
                prefixIcon: Icons.lock_outline,
                isValid: state.newPassword.isValid,
                onChanged: cubit.onChangeNewPassword,
                validator: (_) => state.newPassword.error,
              ),
            );
          },
        ),
        BlocBuilder<ChangePasswordUserCubit, ChangePasswordUserCubitState>(
          buildWhen: (previous, current) =>
              previous.confirmPassword != current.confirmPassword,
          builder: (context, state) {
            return SizedBox(
              width: _fieldWidth,
              child: AppTextField(
                label: 'Confirm Password',
                hintText: 'Enter Confirm Password',
                obscureText: true,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.visiblePassword,
                autofillHints: const [AutofillHints.newPassword],
                prefixIcon: Icons.lock_outline,
                isValid: state.confirmPassword.isValid,
                onChanged: cubit.onChangeConfirmPassword,
                validator: (_) => state.confirmPassword.error,
              ),
            );
          },
        ),
      ],
    );
  }
}
