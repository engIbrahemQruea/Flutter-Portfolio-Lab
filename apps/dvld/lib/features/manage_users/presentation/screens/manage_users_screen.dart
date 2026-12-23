import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/presentation/helpers/user_data_source.dart';
import 'package:dvld/features/manage_users/presentation/logic/cubit/manage_users_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/helpers/enum_user_menu_action.dart';
import 'package:dvld/features/manage_users/presentation/screens/widgets/filter_users_by.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

  Future<EnUserMenuAction?> _showContextMenu(
    BuildContext context,
    Offset globalPosition,
    int selectedUserId,
  ) async {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return null;

    final position = RelativeRect.fromRect(
      Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 1, 1),
      Offset.zero & overlay.size,
    );

    final selectedAction = await showMenu<EnUserMenuAction>(
      context: context,
      position: position,
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      elevation: 10,
      menuPadding: const EdgeInsets.all(8),
      items: [
        _buildMenuItem(
          context,
          EnUserMenuAction.showDetails,
          Icons.person_search_outlined,
          colorScheme.primary,
        ),
        const PopupMenuDivider(height: 2),
        _buildMenuItem(
          context,
          EnUserMenuAction.add,
          Icons.person_add_alt_1_outlined,
          semantic.success,
        ),
        _buildMenuItem(
          context,
          EnUserMenuAction.edit,
          Icons.edit_outlined,
          semantic.warning,
        ),
        _buildMenuItem(
          context,
          EnUserMenuAction.delete,
          Icons.delete_outline_rounded,
          semantic.error,
        ),
        _buildMenuItem(
          context,
          EnUserMenuAction.changePassword,
          Icons.lock_outline_rounded,
          colorScheme.secondary,
        ),
        const PopupMenuDivider(height: 2),
        _buildMenuItem(
          context,
          EnUserMenuAction.sendEmail,
          Icons.mail_outline_rounded,
          colorScheme.onSurfaceVariant,
        ),
        _buildMenuItem(
          context,
          EnUserMenuAction.phoneCall,
          Icons.phone_enabled_outlined,
          colorScheme.onSurfaceVariant,
        ),
      ],
    );

    if (selectedAction == null || !context.mounted) return null;

    return _handleMenuAction(context, selectedAction, selectedUserId, semantic);
  }

  PopupMenuItem<EnUserMenuAction> _buildMenuItem(
    BuildContext context,
    EnUserMenuAction action,
    IconData icon,
    Color color,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopupMenuItem<EnUserMenuAction>(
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

  Future<EnUserMenuAction?> _handleMenuAction(
    BuildContext context,
    EnUserMenuAction action,
    int userId,
    AppSemanticColors semantic,
  ) async {
    bool isOperationSuccess = false;

    switch (action) {
      case EnUserMenuAction.add:
        final result = await context.pushNamed<bool>(
          DRoutes.addUpdateUsersScreen,
        );
        isOperationSuccess = result ?? false;

      case EnUserMenuAction.edit:
        final result = await context.pushNamed<bool>(
          DRoutes.addUpdateUsersScreen,
          queryParameters: {'userId': userId.toString()},
        );
        isOperationSuccess = result ?? false;

      case EnUserMenuAction.delete:
        final confirmAction = await AppDialogs.showConfirmation(
          context: context,
          title: 'Delete User',
          confirmColor: semantic.error,
          icon: Icon(Icons.delete_forever_rounded, color: semantic.error),
          confirmText: 'Delete',
          cancelText: 'Cancel',
          message: 'Are you sure you want to delete this user?',
        );

        if (confirmAction == true && context.mounted) {
          final cubit = context.read<ManageUsersCubit>();
          await cubit.deleteUser(userID: userId);
          if (!context.mounted) return null;

          final afterDeleteState = cubit.state;
          if (afterDeleteState.isFailure) {
            await AppDialogs.showFailure(
              context: context,
              title: 'Error',
              buttonText: 'OK',
              message: afterDeleteState.errorMessage ?? 'Failed to delete user',
            );
          } else {
            await AppDialogs.showSuccess(
              context: context,
              title: 'Success',
              buttonText: 'OK',
              message: 'Deleted User Successfully',
            );
            isOperationSuccess = true;
          }
        }

      case EnUserMenuAction.showDetails:
        final result = await context.pushNamed<bool>(
          DRoutes.showDetailsUserScreen,
          queryParameters: {'userId': userId.toString()},
        );
        isOperationSuccess = result ?? false;

      case EnUserMenuAction.changePassword:
        final result = await context.pushNamed<bool>(
          DRoutes.changePasswordUserScreen,
          queryParameters: {'userId': userId.toString()},
        );
        isOperationSuccess = result ?? false;

      case EnUserMenuAction.sendEmail:
      case EnUserMenuAction.phoneCall:
        break;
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
          'Manage Users Screen',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isShortHeight = constraints.maxHeight < 550;
            return Column(
              children: [
                verticalSpace(isShortHeight ? 8 : 20),
                const FilterUsersBy(),
                verticalSpace(isShortHeight ? 8 : 20),
                Expanded(
                  child: BlocBuilder<ManageUsersCubit, ManageUsersCubitState>(
                    buildWhen: (previous, current) =>
                        previous.users != current.users ||
                        previous.filteredUsers != current.filteredUsers ||
                        previous.selectedFilterOption !=
                            current.selectedFilterOption ||
                        previous.usersStatus != current.usersStatus ||
                        previous.searchQuery != current.searchQuery,
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state.isFailure) {
                        return Center(
                          child: Text(
                            state.errorMessage ?? 'Something went wrong',
                            style: AppTextStyles.bodyLarge(
                              context,
                            ).copyWith(color: semantic.error),
                          ),
                        );
                      }

                      if (state.isSuccess) {
                        final isFiltering = !state.hasNoFilter;
                        final users = isFiltering
                            ? state.filteredUsers
                            : state.users;

                        if (users.isEmpty) {
                          return Center(
                            child: Text(
                              'No Users Found 😔',
                              style: AppTextStyles.titleMedium(context)
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                  ),
                            ),
                          );
                        }

                        return SfDataGrid(
                          source: UserDataSource(users: users),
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
                            child: Text(
                              'Total Users: ${users.length}',
                              style: AppTextStyles.labelLarge(context).copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),

                          onCellTap: (details) =>
                              _handleSecondaryTap(context, details, users),

                          onCellSecondaryTap: (details) =>
                              _handleSecondaryTap(context, details, users),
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
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleSecondaryTap(
    BuildContext context,
    DataGridCellTapDetails details,
    List<UserEntity> users,
  ) async {
    {
      final rowIndex = details.rowColumnIndex.rowIndex;
      if (rowIndex <= 0 || rowIndex > users.length) return;

      final selectedUserId = users[rowIndex - 1].userID;
      if (selectedUserId == null) return;

      final action = await _showContextMenu(
        context,
        details.globalPosition,
        selectedUserId,
      );

      if (context.mounted && action != null) {
        context.read<ManageUsersCubit>().getAllUsers();
      }
    }
  }

  List<GridColumn> _buildGridColumns(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    const columnMap = {
      'user_id': 'User ID',
      'person_id': 'Person ID',
      'user_name': 'User Name',
      'password': 'Password',
      'is_active': 'Is Active',
    };

    return [
      for (final MapEntry(:key, :value) in columnMap.entries)
        GridColumn(
          columnName: key,
          label: Container(
            padding: const EdgeInsets.all(8.0),
            color: colorScheme.surfaceContainerLow,
            alignment: Alignment.center,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
    ];
  }
}
