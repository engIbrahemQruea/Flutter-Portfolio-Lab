import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/enums/enum_filter_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectedFilterDropdownButton extends StatelessWidget {
  const SelectedFilterDropdownButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: DropdownMenuFormField(
        label: Text('Filter Type', style: AppTextStyles.titleLarge(context)),
        textStyle: AppTextStyles.titleMedium(context),
        onSelected: (value) {
          context.read<PersonSelectorCubit>().onSelectedFilterType(value!);
        },
        dropdownMenuEntries: EnFilterTypeOption.values
            .map(
              (option) => DropdownMenuEntry(value: option, label: option.label),
            )
            .toList(),
      ),
    );
  }
}
