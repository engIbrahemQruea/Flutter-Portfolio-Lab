import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/login/presentation/logic/login_screen_cubit/login_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class IsRememberMeCheckboxWidget extends StatelessWidget {
  const IsRememberMeCheckboxWidget({super.key});

  static const double _maxFieldWidth = 350;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<LoginScreenCubit>();

    return BlocBuilder<LoginScreenCubit, LoginScreenCubitState>(
      buildWhen: (previous, current) =>
          previous.isRememberMe != current.isRememberMe,
      builder: (context, state) {
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: CheckboxListTile(
            value: state.isRememberMe,
            activeColor: colorScheme.primary,
            checkColor: colorScheme.onPrimary,
            controlAffinity: ListTileControlAffinity.leading,
            mouseCursor: WidgetStateMouseCursor.clickable,
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            title: Text(
              'Remember Me',
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            subtitle: Text(
              'Save username and password for next login',
              style: AppTextStyles.bodySmall(
                context,
              ).copyWith(color: colorScheme.onSurfaceVariant),
            ),
            onChanged: (bool? value) {
              cubit.onChangeIsRememberMe(isRememberMe: value ?? false);
            },
          ),
        );
      },
    );
  }
}
