import 'dart:async';

import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/logic/cubit/get_all_people_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum PeopleFilterOption {
  none('none', 'None'),
  personId('PersonID', 'Person ID'),
  nationalNo('NationalNo', 'National No'),
  firstName('FirstName', 'First Name');

  const PeopleFilterOption(this.value, this.label);

  final String value;
  final String label;
}

class CustomRowFilterWidget extends StatefulWidget {
  const CustomRowFilterWidget({super.key});

  @override
  State<CustomRowFilterWidget> createState() => _CustomRowFilterWidgetState();
}

class _CustomRowFilterWidgetState extends State<CustomRowFilterWidget> {
  final TextEditingController _searchController = TextEditingController();
  PeopleFilterOption _selectedOption = PeopleFilterOption.none;
  Timer? _debounceTimer;

  bool get _isSearchEnabled => _selectedOption != PeopleFilterOption.none;

  TextInputType get _keyboardType => switch (_selectedOption) {
    PeopleFilterOption.personId => TextInputType.number,
    PeopleFilterOption.nationalNo => TextInputType.text,
    PeopleFilterOption.firstName => TextInputType.text,
    PeopleFilterOption.none => TextInputType.none,
  };

  List<TextInputFormatter> get _inputFormatters => switch (_selectedOption) {
    PeopleFilterOption.personId => [FilteringTextInputFormatter.digitsOnly],
    PeopleFilterOption.nationalNo => [
      FilteringTextInputFormatter.singleLineFormatter,
    ],
    PeopleFilterOption.firstName => [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
    ],
    PeopleFilterOption.none => const [],
  };

  void _triggerSearch(String rawText) {
    _debounceTimer?.cancel();
    final query = rawText.trim();

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final cubit = context.read<GetAllPeopleCubit>();

      switch (_selectedOption) {
        case PeopleFilterOption.firstName:
          cubit.getPeopleByFirstName(firstName: query);
        case PeopleFilterOption.personId:
          final id = int.tryParse(query);
          if (id != null) {
            cubit.getPeopleById(personID: id);
          } else if (query.isEmpty) {
            cubit.getAllPeople();
          }
        case PeopleFilterOption.nationalNo:
          cubit.getPeopleByNationalNo(nationalNo: query);
        case PeopleFilterOption.none:
          cubit.getAllPeople();
      }
    });
  }

  void _onFilterChanged(PeopleFilterOption? newOption) {
    if (newOption == null) return;

    setState(() {
      _selectedOption = newOption;
      _searchController.clear();
    });

    _triggerSearch('');
  }

  void _onClearSearch() {
    _searchController.clear();
    _triggerSearch('');
  }

  Future<void> _onAddPersonPressed() async {
    final isAdded = await context.pushNamed<bool>(
      DRoutes.addUpdatePeopleScreen,
    );
    if (isAdded == true && mounted) {
      await context.read<GetAllPeopleCubit>().getAllPeople();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Wrap(
        spacing: 20,
        runSpacing: 15,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Filter By:',
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: semantic.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<PeopleFilterOption>(
                value: _selectedOption,
                dropdownColor: colorScheme.surface,
                iconEnabledColor: colorScheme.onSurface,
                mouseCursor: WidgetStateMouseCursor.clickable,
                dropdownMenuItemMouseCursor: WidgetStateMouseCursor.clickable,
                style: AppTextStyles.bodyRegular(
                  context,
                ).copyWith(color: colorScheme.onSurface),
                items: PeopleFilterOption.values.map((option) {
                  return DropdownMenuItem<PeopleFilterOption>(
                    value: option,
                    child: Text(
                      option.label,
                      style: AppTextStyles.bodyRegular(
                        context,
                      ).copyWith(color: colorScheme.onSurface),
                    ),
                  );
                }).toList(),
                onChanged: _onFilterChanged,
              ),
            ),
          ),
          if (_isSearchEnabled)
            SizedBox(
              width: 220,
              child: TextField(
                controller: _searchController,
                keyboardType: _keyboardType,
                inputFormatters: _inputFormatters,
                style: AppTextStyles.bodyRegular(
                  context,
                ).copyWith(color: colorScheme.onSurface),
                decoration: InputDecoration(
                  isDense: true,
                  labelText: 'Search ${_selectedOption.label}',
                  labelStyle: AppTextStyles.caption(context),
                  filled: true,
                  fillColor: colorScheme.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: semantic.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Clear',
                    icon: Icon(
                      Icons.clear,
                      size: 18,
                      color: colorScheme.onSurface,
                    ),
                    onPressed: _onClearSearch,
                  ),
                ),
                onChanged: _triggerSearch,
              ),
            ),
          IconButton.outlined(
            tooltip: 'Add Person',
            style: IconButton.styleFrom(
              foregroundColor: colorScheme.primary,
              side: BorderSide(color: semantic.border),
              backgroundColor: colorScheme.surface,
            ),
            onPressed: _onAddPersonPressed,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
