import 'dart:io';

import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/login/presentation/logic/login_screen_cubit/login_screen_cubit.dart';
import 'package:dvld/features/login/presentation/screens/helpers/login_screen_controllers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginButtonWidget extends StatelessWidget {
  const LoginButtonWidget({
    super.key,
    required LoginScreenControllers loginControllers,
  }) : _loginControllers = loginControllers;

  final LoginScreenControllers _loginControllers;

  Future<void> _handleCloseApp(BuildContext context, Color errorColor) async {
    final confirmCloseApp = await AppDialogs.showConfirmation(
      context: context,
      title: 'Close App',
      cancelText: 'No',
      confirmText: 'Yes, Closed',
      icon: Icon(Icons.close, color: errorColor),
      isDestructive: true,
      message: 'Are you sure you want to close the app?',
    );

    if (confirmCloseApp != true || !context.mounted) return;

    await context.read<LoginScreenCubit>().forgetMe();
    if (!context.mounted) return;

    // await SystemNavigator.pop();
    await exit(0);
  }

  void _handleLogin(BuildContext context) {
    final isValid = _loginControllers.formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    context.read<LoginScreenCubit>().loginSaveButton(
      userName: _loginControllers.userNameController.text.trim(),
      password: _loginControllers.passwordController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 12,
      children: [
        AppButton.custom(
          label: 'Close',
          icon: Icon(Icons.close, size: 20, color: semantic.error),
          onPressed: () => _handleCloseApp(context, semantic.error),
        ),
        AppButton.custom(
          label: 'Login',
          icon: Icon(Icons.login, size: 20, color: colorScheme.onPrimary),
          onPressed: () => _handleLogin(context),
        ),
      ],
    );
  }
}
