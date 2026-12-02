import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/login/presentation/screens/helpers/login_screen_controllers.dart';
import 'package:material_ui/material_ui.dart';

class PasswordTextFormField extends StatelessWidget {
  const PasswordTextFormField({
    super.key,
    required LoginScreenControllers loginControllers,
  }) : _loginControllers = loginControllers;

  final LoginScreenControllers _loginControllers;

  static const int _maxPasswordLength = 30;
  static const double _maxFieldWidth = 350;

  String? _validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
      child: AppTextField(
        label: 'Password',
        controller: _loginControllers.passwordController,
        hintText: 'Enter Password',
        prefixIcon: Icons.lock,
        textInputAction: TextInputAction.done,
        obscureText: true,
        maxLength: _maxPasswordLength,
        validator: _validatePassword,
      ),
    );
  }
}
