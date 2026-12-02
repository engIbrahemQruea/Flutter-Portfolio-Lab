import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FilterInput extends StatelessWidget {
  const FilterInput({super.key});

  static const double _maxInputWidth = 220;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<PersonSelectorCubit>();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxInputWidth),
      child: TextField(
        style: AppTextStyles.bodyMedium(
          context,
        ).copyWith(color: colorScheme.onSurface),
        decoration: InputDecoration(
          labelText: 'Search',
          labelStyle: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: colorScheme.onSurfaceVariant),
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
          suffixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
        ),
        onChanged: cubit.onChangedFilterValue,
      ),
    );
  }
}
