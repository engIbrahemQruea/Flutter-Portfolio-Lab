import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/helpers/enum_users_filter_option.dart';
import 'package:dvld/features/manage_users/presentation/logic/cubit/manage_users_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class IsActiveOptionDropDownMenuFieldWidget extends StatelessWidget {
  const IsActiveOptionDropDownMenuFieldWidget({super.key});

  static const double _maxFieldWidth = 200;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<ManageUsersCubit>();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
      child: DropdownMenuFormField<IsActiveOption>(
        initialSelection: IsActiveOption.all,
        expandedInsets: EdgeInsets.zero,
        textStyle: AppTextStyles.bodyMedium(
          context,
        ).copyWith(color: colorScheme.onSurface),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerLow,
          labelStyle: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: colorScheme.onSurfaceVariant),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: colorScheme.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: colorScheme.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colorScheme.surfaceContainer),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
          ),
        ),
        dropdownMenuEntries: [
          for (final option in IsActiveOption.values)
            DropdownMenuEntry<IsActiveOption>(
              value: option,
              label: option.label,
              style: MenuItemButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                textStyle: AppTextStyles.bodyMedium(context),
              ),
            ),
        ],
        onSelected: (IsActiveOption? newOption) {
          if (newOption == null) return;
          cubit.onSelectedFilterIsActiveOption(newOption);
        },
      ),
    );
  }
}
