import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/drivers_enum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class DriverFilterBar extends StatefulWidget {
  const DriverFilterBar({
    super.key,
    required this.selectedColumn,
    required this.filterValue,
    required this.onColumnChanged,
    required this.onValueChanged,
  });

  final DriverFilterColumn selectedColumn;
  final String filterValue;
  final ValueChanged<DriverFilterColumn> onColumnChanged;
  final ValueChanged<String> onValueChanged;

  @override
  State<DriverFilterBar> createState() => _DriverFilterBarState();
}

class _DriverFilterBarState extends State<DriverFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.filterValue);
  }

  @override
  void didUpdateWidget(covariant DriverFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filterValue != widget.filterValue &&
        _searchController.text != widget.filterValue) {
      _searchController.value = TextEditingValue(
        text: widget.filterValue,
        selection: TextSelection.collapsed(offset: widget.filterValue.length),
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
    final filterActive = widget.selectedColumn.fieldName != null;

    final fieldStyle = AppTextStyles.bodyMedium(context);
    final hintStyle = AppTextStyles.bodySmall(
      context,
    ).copyWith(color: colorScheme.onSurfaceVariant);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Filter By',
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            horizontalSpace(10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                border: Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<DriverFilterColumn>(
                  value: widget.selectedColumn,
                  style: fieldStyle,
                  dropdownColor: colorScheme.surfaceContainerLow,
                  items: DriverFilterColumn.values
                      .map(
                        (col) => DropdownMenuItem(
                          value: col,
                          child: Text(col.label, style: fieldStyle),
                        ),
                      )
                      .toList(),
                  onChanged: (col) {
                    if (col != null) {
                      widget.onColumnChanged(col);
                      widget.onValueChanged('');
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        if (filterActive)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
            child: TextField(
              key: ValueKey(widget.selectedColumn.isNumeric),
              controller: _searchController,
              style: fieldStyle,
              keyboardType: widget.selectedColumn.isNumeric
                  ? TextInputType.number
                  : TextInputType.text,
              inputFormatters: widget.selectedColumn.isNumeric
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,
              onChanged: widget.onValueChanged,
              decoration: InputDecoration(
                filled: true,
                fillColor: colorScheme.surfaceContainerLow,
                hintText: 'Search by ${widget.selectedColumn.label}...',
                hintStyle: hintStyle,
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                ),
                suffixIcon: widget.filterValue.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear',
                        icon: Icon(
                          Icons.clear,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          widget.onValueChanged('');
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
      ],
    );
  }
}
