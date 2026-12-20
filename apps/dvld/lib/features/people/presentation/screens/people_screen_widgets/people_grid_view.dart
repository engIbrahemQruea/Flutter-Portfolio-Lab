import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/cls_utility.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/presentation/logic/cubit/get_all_people_cubit.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/people_data_source.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/people_grid_columns.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/person_menu_action.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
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
    final imagePersonPath = people
        .firstWhere((person) => person.personId == personId)
        .imagePath;
    final personName = people
        .firstWhere((person) => person.personId == personId)
        .firstName;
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
        final confirmDelete = await AppDialogs.showConfirmation(
          context: context,
          title: 'Confirm Deletion Person',
          confirmText: 'Delete',
          cancelText: 'Cancel',
          confirmColor: Theme.of(context).colorScheme.error,
          icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
          message: 'Are you sure you want to delete this $personName ?',
        );
        var result = false;
        if (confirmDelete == true && context.mounted) {
          await context.read<GetAllPeopleCubit>().deletePeople(
            personID: personId,
          );
          if (imagePersonPath != null && imagePersonPath.isNotEmpty) {
            result = ClsUtility.deleteImageFileIfExists(imagePersonPath);
          }
        }
        return result;

      case PersonMenuAction.showDetails:
        final result = await context.pushNamed<bool>(
          DRoutes.personDetailsScreen,
          queryParameters: {'personId': personId.toString()},
        );
        return result ?? false;

      case PersonMenuAction.sendEmail:
        await AppDialogs.showWarning(
          context: context,
          title: 'Send Email',
          buttonText: 'OK',
          message: 'This feature is not implemented yet.',
        );
        return false;
      case PersonMenuAction.phoneCall:
        await AppDialogs.showWarning(
          context: context,
          title: 'Phone Call',
          buttonText: 'OK',
          message: 'This feature is not implemented yet.',
        );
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
      onCellTap: (details) =>
          _handleCellSecondaryTap(context, details, dataSource),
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
