import 'package:dvld/core/helpers/extensions_x/enum_users_filter_option_x.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/logic/cubit/manage_users_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchTextFormField extends StatelessWidget {
  const SearchTextFormField({super.key});

  static const double _maxFieldWidth = 220;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<ManageUsersCubit>();

    return BlocBuilder<ManageUsersCubit, ManageUsersCubitState>(
      buildWhen: (previous, current) =>
          previous.searchQuery != current.searchQuery ||
          previous.selectedFilterOption != current.selectedFilterOption ||
          previous.hasNoFilter != current.hasNoFilter,
      builder: (context, state) {
        if (state.hasNoFilter) {
          return const SizedBox.shrink();
        }

        final filter = state.selectedFilterOption;
        final query = state.searchQuery ?? '';
        final hasQuery = query.isNotEmpty;

        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: TextFormField(
            key: ValueKey('user_search_${filter.name}'),
            initialValue: query,
            keyboardType: filter.keyboardType,
            inputFormatters: filter.inputFormatters,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Search by ${filter.label}',
              labelStyle: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: colorScheme.onSurfaceVariant),
              filled: true,
              fillColor: colorScheme.surfaceContainerLow,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              suffixIcon: hasQuery
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      tooltip: 'Clear',
                      onPressed: cubit.clearSearch,
                    )
                  : null,
            ),
            onChanged: cubit.onSearchQueryChanged,
          ),
        );
      },
    );
  }
}
