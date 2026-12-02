import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/helpers/add_update_user_screen_controllers.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/login_info_tab_widgets/login_info_tab_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginInfoTab extends StatelessWidget {
  const LoginInfoTab({super.key, required this.controllers});

  final AddUpdateUserScreenControllers controllers;

  @override
  Widget build(BuildContext context) {
    final isTabEnabled = context.select(
      (AddUpdateUserFormCubit cubit) => cubit.state.isEnabledTab,
    );

    return IgnorePointer(
      ignoring: isTabEnabled,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isTabEnabled ? 0.45 : 1.0,
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('login_info_tab_scroll'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            children: [
              UserIDTextForm(controller: controllers.userIdController),
              verticalSpace(15),
              UserNameTextFormField(controller: controllers.userNameController),
              verticalSpace(15),
              PasswordTextFormField(controller: controllers.passwordController),
              verticalSpace(15),
              ConfirmPassTextFormField(
                controller: controllers.confirmPasswordController,
              ),
              verticalSpace(15),
              const IsActiveCheckboxListTile(),
              verticalSpace(16),
            ],
          ),
        ),
      ),
    );
  }
}
