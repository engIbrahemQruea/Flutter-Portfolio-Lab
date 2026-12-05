import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

const Map<String, String> kPeopleGridColumns = {
  'person_id': 'Person ID',
  'national_no': 'National No',
  'first_name': 'First Name',
  'second_name': 'Second Name',
  'third_name': 'Third Name',
  'last_name': 'Last Name',
  'gender': 'Gender',
  'date_of_birth': 'Date of Birth',
  'email': 'Email',
  'phone': 'Phone',
};

List<GridColumn> buildPeopleGridColumns(BuildContext context) {
  return kPeopleGridColumns.entries.map((entry) {
    return GridColumn(
      columnName: entry.key,
      filterPopupMenuOptions: entry.key == 'person_id'
          ? const FilterPopupMenuOptions(filterMode: FilterMode.checkboxFilter)
          : null,
      label: Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        child: Text(
          entry.value,
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }).toList();
}
