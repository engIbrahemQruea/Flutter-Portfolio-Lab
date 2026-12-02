import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/helpers/enum_users_filter_option.dart';
import 'package:dvld/features/manage_users/presentation/logic/cubit/manage_users_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/widgets/is_active_option_drop_down_menu_field_widget.dart';
import 'package:dvld/features/manage_users/presentation/screens/widgets/search_text_form_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FilterUsersBy extends StatelessWidget {
  const FilterUsersBy({super.key});

  static const double _filterDropdownWidth = 200;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<ManageUsersCubit>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                Text(
                  'Filter By:',
                  style: AppTextStyles.labelLarge(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _filterDropdownWidth,
                  ),
                  child: DropdownMenuFormField<EnUsersFilterOption>(
                    initialSelection: EnUsersFilterOption.none,
                    expandedInsets: EdgeInsets.zero,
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
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    menuStyle: MenuStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        colorScheme.surfaceContainer,
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: colorScheme.outlineVariant),
                        ),
                      ),
                    ),
                    dropdownMenuEntries: [
                      for (final option in EnUsersFilterOption.values)
                        DropdownMenuEntry<EnUsersFilterOption>(
                          value: option,
                          label: option.label,
                          style: MenuItemButton.styleFrom(
                            foregroundColor: colorScheme.onSurface,
                            textStyle: AppTextStyles.bodyMedium(context),
                          ),
                        ),
                    ],
                    onSelected: (EnUsersFilterOption? newOption) {
                      if (newOption == null) return;
                      cubit.onChangeFilterOption(newOption);
                    },
                  ),
                ),
                BlocBuilder<ManageUsersCubit, ManageUsersCubitState>(
                  buildWhen: (previous, current) =>
                      previous.selectedFilterOption !=
                      current.selectedFilterOption,
                  builder: (context, state) {
                    return state.selectedFilterOption ==
                            EnUsersFilterOption.isActive
                        ? const IsActiveOptionDropDownMenuFieldWidget()
                        : const SearchTextFormField();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          IconButton.outlined(
            tooltip: 'Add User',
            style: IconButton.styleFrom(
              foregroundColor: colorScheme.primary,
              side: BorderSide(color: colorScheme.outlineVariant),
              backgroundColor: colorScheme.surfaceContainerLow,
            ),
            onPressed: () async {
              final isAdded = await context.pushNamed<bool>(
                DRoutes.addUpdateUsersScreen,
              );
              if (isAdded == true && context.mounted) {
                await cubit.getAllUsers();
              }
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
