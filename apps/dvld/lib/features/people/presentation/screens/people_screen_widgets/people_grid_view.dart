import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/presentation/logic/cubit/get_all_people_cubit.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/people_data_source.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/people_grid_columns.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/person_menu_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class PeopleGridView extends StatelessWidget {
  const PeopleGridView({super.key, required this.people});

  final List<PeopleEntity> people;

  Future<void> _handleCellSecondaryTap(
    BuildContext context,
    DataGridCellTapDetails details,
    PeopleDataSource dataSource,
  ) async {
    final rowIndex = details.rowColumnIndex.rowIndex;
    if (rowIndex <= 0) return;

    final rawId = dataSource.rows[rowIndex - 1].getCells()[0].value;
    final selectedPersonId = rawId is int ? rawId : int.tryParse('$rawId');
    if (selectedPersonId == null) return;

    final selectedAction = await showPersonContextMenu(
      context: context,
      details: details,
      selectedPersonId: selectedPersonId,
    );

    if (selectedAction == null || !context.mounted) return;

    final isSuccess = await _executeMenuAction(
      context: context,
      action: selectedAction,
      personId: selectedPersonId,
    );

    if (isSuccess && context.mounted) {
      await context.read<GetAllPeopleCubit>().getAllPeople();
    }
  }

  Future<bool> _executeMenuAction({
    required BuildContext context,
    required PersonMenuAction action,
    required int personId,
  }) async {
    switch (action) {
      case PersonMenuAction.add:
        final result = await context.pushNamed<bool>(
          DRoutes.addUpdatePeopleScreen,
        );
        return result ?? false;

      case PersonMenuAction.edit:
        final result = await context.pushNamed<bool>(
          DRoutes.addUpdatePeopleScreen,
          queryParameters: {'personId': personId.toString()},
        );
        return result ?? false;

      case PersonMenuAction.delete:
        await context.read<GetAllPeopleCubit>().deletePeople(
          personID: personId,
        );
        return true;

      case PersonMenuAction.showDetails:
        final result = await context.pushNamed<bool>(
          DRoutes.personDetailsScreen,
          queryParameters: {'personId': personId.toString()},
        );
        return result ?? false;

      case PersonMenuAction.sendEmail:
      case PersonMenuAction.phoneCall:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final dataSource = PeopleDataSource(context: context, people: people);
    return SfDataGrid(
      source: dataSource,
      selectionMode: SelectionMode.single,
      showCheckboxColumn: true,
      onCheckboxValueChanged: (_) {},
      onCellSecondaryTap: (details) =>
          _handleCellSecondaryTap(context, details, dataSource),
      allowSorting: true,
      allowFiltering: true,
      showColumnHeaderIconOnHover: true,
      columnWidthMode: ColumnWidthMode.auto,
      columnWidthCalculationRange: ColumnWidthCalculationRange.allRows,
      gridLinesVisibility: GridLinesVisibility.both,
      headerGridLinesVisibility: GridLinesVisibility.both,
      // يساعد في وضوح خطوط الشبكة والاختيار مع Light و Dark
      //gridLineColor: semantic.border,
      //headerGridLineColor: semantic.border,
      columns: buildPeopleGridColumns(context),
    );
  }
}
