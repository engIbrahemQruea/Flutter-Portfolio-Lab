import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/enums/enum_filter_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectedFilterDropdownButton extends StatelessWidget {
  const SelectedFilterDropdownButton({super.key});

  static const double _maxDropdownWidth = 185;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<PersonSelectorCubit>();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxDropdownWidth),
      child: DropdownMenuFormField<EnFilterTypeOption>(
        expandedInsets: EdgeInsets.zero,
        label: Text(
          'Filter Type',
          style: AppTextStyles.labelLarge(
            context,
          ).copyWith(color: colorScheme.onSurfaceVariant),
        ),
        textStyle: AppTextStyles.bodyMedium(
          context,
        ).copyWith(color: colorScheme.onSurface),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerLow,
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
        onSelected: (EnFilterTypeOption? value) {
          if (value == null) return;
          cubit.onSelectedFilterType(value);
        },
        dropdownMenuEntries: [
          for (final option in EnFilterTypeOption.values)
            DropdownMenuEntry<EnFilterTypeOption>(
              value: option,
              label: option.label,
              style: MenuItemButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                textStyle: AppTextStyles.bodyMedium(context),
              ),
            ),
        ],
      ),
    );
  }
}
