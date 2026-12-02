import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/test_types/ui/logic/test_types_screen_cubit/test_types_screen_cubit.dart';
import 'package:dvld/features/tests/test_types/ui/widgets/test_types_screen_widgets/test_types_data_source.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

enum TestTypesMenuAction {
  edit('Edit');

  final String label;
  const TestTypesMenuAction(this.label);
}

class TestTypesScreen extends StatelessWidget {
  const TestTypesScreen({super.key});

  Future<TestTypesMenuAction?> _showContextMenu(
    BuildContext context,
    DataGridCellTapDetails details,
    int selectedTestTypesId,
  ) async {
    final colorScheme = Theme.of(context).colorScheme;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return null;

    final position = RelativeRect.fromRect(
      Rect.fromLTWH(details.globalPosition.dx, details.globalPosition.dy, 1, 1),
      Offset.zero & overlay.size,
    );

    final selectedAction = await showMenu<TestTypesMenuAction>(
      context: context,
      position: position,
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      elevation: 10,
      menuPadding: const EdgeInsets.all(6),
      items: [
        _buildMenuItem(
          context: context,
          action: TestTypesMenuAction.edit,
          icon: Icons.edit_outlined,
          color: colorScheme.primary,
        ),
      ],
    );

    if (selectedAction == null || !context.mounted) return null;

    return _handleMenuAction(context, selectedAction, selectedTestTypesId);
  }

  PopupMenuItem<TestTypesMenuAction> _buildMenuItem({
    required BuildContext context,
    required TestTypesMenuAction action,
    required IconData icon,
    required Color color,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopupMenuItem<TestTypesMenuAction>(
      value: action,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              action.label,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Future<TestTypesMenuAction?> _handleMenuAction(
    BuildContext context,
    TestTypesMenuAction action,
    int testTypeId,
  ) async {
    bool isOperationSuccess = false;

    switch (action) {
      case TestTypesMenuAction.edit:
        final result = await context.pushNamed<bool>(
          DRoutes.updateTestTypesScreen,
          queryParameters: {'testTypeId': testTypeId.toString()},
        );
        isOperationSuccess = result ?? false;
    }

    return isOperationSuccess ? action : null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Test Types',
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(color: colorScheme.onSurface),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
                  BlocBuilder<TestTypesScreenCubit, TestTypesScreenCubitState>(
                    buildWhen: (previous, current) =>
                        previous.runtimeType != current.runtimeType ||
                        previous != current,
                    builder: (context, state) {
                      if (state is TestTypesScreenCubitLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is TestTypesScreenCubitFailure) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              state.errorMessage,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyLarge(
                                context,
                              ).copyWith(color: semantic.error),
                            ),
                          ),
                        );
                      }

                      if (state is TestTypesScreenCubitSuccess) {
                        final testTypes = state.testTypesList;

                        if (testTypes.isEmpty) {
                          return Center(
                            child: Text(
                              'No Test Types Found 😔',
                              style: AppTextStyles.titleMedium(context)
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          );
                        }

                        return SfDataGrid(
                          source: TestTypesDataSource(testTypes: testTypes),
                          selectionMode: SelectionMode.single,
                          allowSorting: true,
                          allowColumnsResizing: true,
                          allowFiltering: true,
                          showColumnHeaderIconOnHover: true,
                          columnWidthMode: ColumnWidthMode.fitByColumnName,
                          columnWidthCalculationRange:
                              ColumnWidthCalculationRange.visibleRows,
                          gridLinesVisibility: GridLinesVisibility.both,
                          headerGridLinesVisibility: GridLinesVisibility.both,
                          footer: Container(
                            alignment: Alignment.center,
                            color: colorScheme.surfaceContainerLow,
                            child: Text(
                              'Total Records: ${testTypes.length}',
                              style: AppTextStyles.labelLarge(context).copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          onCellSecondaryTap: (details) async {
                            final rowIndex = details.rowColumnIndex.rowIndex;
                            if (rowIndex <= 0 || rowIndex > testTypes.length) {
                              return;
                            }

                            final selectedTestTypesId =
                                testTypes[rowIndex - 1].testTypeId;
                            if (selectedTestTypesId == null) return;

                            final action = await _showContextMenu(
                              context,
                              details,
                              selectedTestTypesId,
                            );

                            if (context.mounted && action != null) {
                              await context
                                  .read<TestTypesScreenCubit>()
                                  .getAllTestTypes();
                            }
                          },
                          columns: _buildGridColumns(context),
                        );
                      }

                      return Center(
                        child: Text(
                          'No Data Found',
                          style: AppTextStyles.bodyLarge(
                            context,
                          ).copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  List<GridColumn> _buildGridColumns(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    const columnMap = {
      'test_type_id': 'Test Type ID',
      'test_type_title': 'Title',
      'test_type_description': 'Description',
      'test_type_fee': 'Fee',
    };

    return [
      for (final MapEntry(:key, :value) in columnMap.entries)
        GridColumn(
          columnName: key,
          label: Container(
            color: colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.all(8.0),
            alignment: Alignment.center,
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge(context).copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
    ];
  }
}
