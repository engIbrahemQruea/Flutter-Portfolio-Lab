import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/add_person_button.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/filter_input.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/search_button.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/selected_filter.dart';
import 'package:flutter/material.dart';

class PersonFilter extends StatelessWidget {
  const PersonFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card.outlined(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Find By :',
                style: AppTextStyles.titleMedium(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              horizontalSpace(10),
              const SelectedFilterDropdownButton(),
              horizontalSpace(10),
              const SizedBox(width: 200, child: FilterInput()),
              horizontalSpace(10),
              const SearchButton(),
              horizontalSpace(8),
              const AddPersonButton(),
            ],
          ),
        ),
      ),
    );
  }
}
