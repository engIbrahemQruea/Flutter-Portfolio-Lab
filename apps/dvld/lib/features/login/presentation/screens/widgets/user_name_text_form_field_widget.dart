import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/login/presentation/screens/helpers/login_screen_controllers.dart';
import 'package:material_ui/material_ui.dart';

class UserNameTextFormField extends StatelessWidget {
  const UserNameTextFormField({
    super.key,
    required LoginScreenControllers loginControllers,
  }) : _loginControllers = loginControllers;

  final LoginScreenControllers _loginControllers;

  static const int _maxUsernameLength = 20;
  static const double _maxFieldWidth = 350;

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
      child: AppTextField(
        label: 'Username',
        controller: _loginControllers.userNameController,
        hintText: 'Enter Username',
        autoFocus: true,
        textInputAction: TextInputAction.next,
        prefixIcon: Icons.person,
        maxLength: _maxUsernameLength,
        validator: _validateUsername,
      ),
    );
  }
}
