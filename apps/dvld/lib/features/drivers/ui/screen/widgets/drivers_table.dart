import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/drivers/domain/entities/read_entity/drivers_item_entity.dart';
import 'package:dvld/features/drivers/ui/logic/drivers_screen_cubit/drivers_screen_cubit.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/driver_filter_bar.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/driver_show_context_menu.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/drivers_table_data_source.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class DriversTable extends StatelessWidget {
  const DriversTable({super.key});

  static const Map<String, String> _columnMap = {
    'driverID': 'Driver ID',
    'personID': 'Person ID',
    'nationalNo': 'National No',
    'fullName': 'Full Name',
    'createdDate': 'Created Date',
    'activeLicenses': 'Active Licenses',
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final driversCubit = context.read<DriversScreenCubit>();

    return BlocBuilder<DriversScreenCubit, DriversScreenCubitState>(
      builder: (context, state) {
        return switch (state) {
          DriversScreenCubitLoading() => Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          ),
          DriversScreenCubitFailure(:final errorMessage) => Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: colorScheme.error),
              ),
            ),
          ),
          DriversScreenCubitLoaded(:final filtered) => LayoutBuilder(
            builder: (context, constraints) {
              final isShortHeight = constraints.maxHeight < 550;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DriverFilterBar(
                    filterValue: state.filterValue,
                    selectedColumn: state.filterColumn,
                    onColumnChanged: (column) =>
                        driversCubit.onFilterChanged(column: column),
                    onValueChanged: (value) =>
                        driversCubit.onFilterChanged(value: value),
                  ),
                  verticalSpace(isShortHeight ? 6 : 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      'Total Records: ${filtered.length}',
                      style: AppTextStyles.bodyLarge(context).copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  verticalSpace(isShortHeight ? 6 : 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 18,
                              ),
                              child: Text(
                                'No drivers found matching your search criteria.',
                                style: AppTextStyles.bodyMedium(
                                  context,
                                ).copyWith(color: colorScheme.onSurfaceVariant),
                                textAlign: TextAlign.center,
                                softWrap: true,
                              ),
                            ),
                          )
                        : SfDataGrid(
                            source: DriversTableDataSource(listDrivers: filtered),
                            selectionMode: SelectionMode.single,
                            allowSorting: true,
                            allowFiltering: true,
                            showColumnHeaderIconOnHover: true,
                            columnWidthMode: ColumnWidthMode.auto,
                            columnWidthCalculationRange:
                                ColumnWidthCalculationRange.allRows,
                            gridLinesVisibility: GridLinesVisibility.both,
                            headerGridLinesVisibility: GridLinesVisibility.both,
                            footer: Container(
                              alignment: Alignment.center,
                              color: colorScheme.surfaceContainerLow,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Total Records: ${filtered.length}',
                                style: AppTextStyles.titleSmall(
                                  context,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            onCellTap: (details) => _handleSecondaryTap(
                              details,
                              filtered,
                              context,
                              driversCubit,
                              state,
                            ),
                            onCellSecondaryTap: (details) => _handleSecondaryTap(
                              details,
                              filtered,
                              context,
                              driversCubit,
                              state,
                            ),
                            columns: _buildGridColumns(context),
                          ),
                  ),
                ],
              );
            },
          ),
          _ => Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'No drivers found matching your search criteria.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        };
      },
    );
  }

  Future<void> _handleSecondaryTap(
    DataGridCellTapDetails details,
    List<DriversItemEntity> filtered,
    BuildContext context,
    DriversScreenCubit driversCubit,
    DriversScreenCubitLoaded state,
  ) async {
    {
      final rowIndex = details.rowColumnIndex.rowIndex;
      if (rowIndex <= 0 || rowIndex > filtered.length) {
        return;
      }

      final selectedDriver = filtered[rowIndex - 1];
      final selectedPersonId = selectedDriver.personID;

      final selectedAction = await context.showDriverContextMenu(
        details.globalPosition,
      );

      if (selectedAction == null || !context.mounted) {
        return;
      }

      final isSuccess = await handleDriverMenuAction(
        context,
        selectedAction,
        selectedPersonId,
      );

      if (isSuccess && context.mounted) {
        driversCubit.onFilterChanged(value: state.filterValue);
      }
    }
  }

  List<GridColumn> _buildGridColumns(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final headerStyle = AppTextStyles.titleSmall(
      context,
    ).copyWith(fontWeight: FontWeight.w700, color: colorScheme.onSurface);

    return [
      for (final MapEntry(:key, :value) in _columnMap.entries)
        GridColumn(
          columnName: key,
          label: Container(
            color: colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.all(8),
            alignment: Alignment.center,
            child: Text(
              value,
              style: headerStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
    ];
  }
}
