import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/add_person_button.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/filter_input.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/search_button.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/selected_filter.dart';
import 'package:material_ui/material_ui.dart';

class PersonFilter extends StatelessWidget {
  const PersonFilter({super.key});

  static const double _minInputWidth = 160;
  static const double _maxInputWidth = 220;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card.outlined(
      elevation: 0,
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
            spacing: 10,
            children: [
              Text(
                'Find By :',
                style: AppTextStyles.titleMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SelectedFilterDropdownButton(),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: _minInputWidth,
                  maxWidth: _maxInputWidth,
                ),
                child: const FilterInput(),
              ),
              const SearchButton(),
              const AddPersonButton(),
            ],
          ),
        ),
      ),
    );
  }
}
