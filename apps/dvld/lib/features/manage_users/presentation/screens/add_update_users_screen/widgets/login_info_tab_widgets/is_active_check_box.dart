import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class IsActiveCheckboxListTile extends StatelessWidget {
  const IsActiveCheckboxListTile({super.key});

  static const double _tileWidth = 250;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final cubit = context.read<AddUpdateUserFormCubit>();

    return BlocBuilder<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
      buildWhen: (previous, current) => previous.isActive != current.isActive,
      builder: (context, state) {
        return SizedBox(
          width: _tileWidth,
          child: CheckboxListTile(
            value: state.isActive,
            activeColor: semantic.success,
            checkColor: colorScheme.onPrimary,
            mouseCursor: WidgetStateMouseCursor.clickable,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            title: Text(
              'Is Active',
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'To Enable User Account',
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: colorScheme.onSurfaceVariant),
            ),
            onChanged: (bool? value) {
              if (value != null) {
                cubit.onCheckIsActive(value);
              }
            },
          ),
        );
      },
    );
  }
}
