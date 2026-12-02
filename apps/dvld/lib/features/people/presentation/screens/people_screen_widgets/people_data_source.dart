import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class PeopleDataSource extends DataGridSource {
  PeopleDataSource({
    required BuildContext context,
    required List<PeopleEntity> people,
  }) : _context = context {
    _dataGridRows = people.map<DataGridRow>(_mapPersonToRow).toList();
  }

  final BuildContext _context;
  late final List<DataGridRow> _dataGridRows;

  static String _formatGender(int? gender) => switch (gender) {
    0 => 'Male',
    1 => 'Female',
    _ => '---',
  };

  DataGridRow _mapPersonToRow(PeopleEntity person) {
    return DataGridRow(
      cells: [
        DataGridCell<int?>(columnName: 'person_id', value: person.personId),
        DataGridCell<String>(
          columnName: 'national_no',
          value: person.nationalNo ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'first_name',
          value: person.firstName ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'second_name',
          value: person.secondName ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'third_name',
          value: person.thirdName ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'last_name',
          value: person.lastName ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'gender',
          value: _formatGender(person.gender),
        ),
        DataGridCell<String>(
          columnName: 'date_of_birth',
          value: person.dateOfBirth ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'email',
          value: person.email ?? '---',
        ),
        DataGridCell<String>(
          columnName: 'phone',
          value: person.phone ?? '---',
        ),
      ],
    );
  }

  Alignment _alignmentForColumn(String columnName) => switch (columnName) {
    'person_id' || 'national_no' => Alignment.centerRight,
    _ => Alignment.centerLeft,
  };

  @override
  List<DataGridRow> get rows => _dataGridRows;

  @override
  DataGridRowAdapter? buildRow(DataGridRow row) {
    final semantic =
        Theme.of(_context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final rowIndex = _dataGridRows.indexOf(row);
    final isOddRow = rowIndex.isOdd;

    return DataGridRowAdapter(
      color: isOddRow ? semantic.surfaceAlt.withValues(alpha: 0.45) : null,
      cells: row.getCells().map<Widget>((cell) {
        final displayText = cell.value?.toString() ?? '---';
        final isIdColumn = cell.columnName == 'person_id';

        return Container(
          alignment: _alignmentForColumn(cell.columnName),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            displayText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: isIdColumn
                ? AppTextStyles.bodyMedium(_context).copyWith(
                    fontWeight: FontWeight.w600,
                  )
                : AppTextStyles.bodyRegular(_context),
          ),
        );
      }).toList(),
    );
  }
}