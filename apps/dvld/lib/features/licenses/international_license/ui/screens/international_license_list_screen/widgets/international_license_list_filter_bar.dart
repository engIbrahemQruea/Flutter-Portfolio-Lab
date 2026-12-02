import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/widgets/international_license_list_enums.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class InternationalLicenseListFilterBar extends StatefulWidget {
  const InternationalLicenseListFilterBar({
    super.key,
    required this.column,
    required this.textValue,
    required this.boolValue,
    required this.onColumnChanged,
    required this.onTextChanged,
    required this.onBoolChanged,
  });

  final InternationalLicenseListFilterColumn column;
  final String textValue;
  final bool? boolValue;
  final ValueChanged<InternationalLicenseListFilterColumn> onColumnChanged;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<bool?> onBoolChanged;

  @override
  State<InternationalLicenseListFilterBar> createState() =>
      _InternationalLicenseListFilterBarState();
}

class _InternationalLicenseListFilterBarState
    extends State<InternationalLicenseListFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.textValue);
  }

  @override
  void didUpdateWidget(
    covariant InternationalLicenseListFilterBar oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.textValue != widget.textValue &&
        _searchController.text != widget.textValue) {
      _searchController.value = TextEditingValue(
        text: widget.textValue,
        selection: TextSelection.collapsed(offset: widget.textValue.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fieldStyle = AppTextStyles.bodyMedium(context);
    final hintStyle = AppTextStyles.bodySmall(context).copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    final dropdownDecoration = BoxDecoration(
      color: colorScheme.surfaceContainerLow,
      border: Border.all(color: colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(12),
    );

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: dropdownDecoration,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<InternationalLicenseListFilterColumn>(
              value: widget.column,
              style: fieldStyle,
              dropdownColor: colorScheme.surfaceContainerLow,
              items: InternationalLicenseListFilterColumn.values
                  .map(
                    (col) => DropdownMenuItem(
                      value: col,
                      child: Text(col.label, style: fieldStyle),
                    ),
                  )
                  .toList(),
              onChanged: (col) {
                if (col != null) widget.onColumnChanged(col);
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        switch (widget.column.inputType) {
          FilterInputType.text => Expanded(
            child: TextField(
              key: ValueKey(widget.column.isNumeric),
              controller: _searchController,
              style: fieldStyle,
              keyboardType: widget.column.isNumeric
                  ? TextInputType.number
                  : TextInputType.text,
              inputFormatters: widget.column.isNumeric
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,
              onChanged: widget.onTextChanged,
              decoration: InputDecoration(
                filled: true,
                fillColor: colorScheme.surfaceContainerLow,
                hintText: 'Search by ${widget.column.label}...',
                hintStyle: hintStyle,
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                ),
                suffixIcon: widget.textValue.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear',
                        icon: Icon(
                          Icons.clear,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          widget.onTextChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
          FilterInputType.booleanDropdown => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: dropdownDecoration,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<bool?>(
                  value: widget.boolValue,
                  isExpanded: true,
                  style: fieldStyle,
                  dropdownColor: colorScheme.surfaceContainerLow,
                  hint: Text('All', style: hintStyle),
                  items: [
                    DropdownMenuItem(
                      value: true,
                      child: Text('Yes — Active', style: fieldStyle),
                    ),
                    DropdownMenuItem(
                      value: false,
                      child: Text('No — Active', style: fieldStyle),
                    ),
                  ],
                  onChanged: widget.onBoolChanged,
                ),
              ),
            ),
          ),
          FilterInputType.none => const Spacer(),
        },
      ],
    );
  }
}