import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_item_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/helper_list_local_dr_li_app/list_local_d_l_app_data_source.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/logic/local_driving_license_applications_list_screen_cubit/local_driving_license_applications_list_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/widgets/local_driving_license_application_context_menu/local_d_l_application_show_context_menu.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/widgets/local_driving_license_application_filter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class ListLocalDrivingLicenseApplicationsScreen extends StatefulWidget {
  const ListLocalDrivingLicenseApplicationsScreen({super.key});

  @override
  State<ListLocalDrivingLicenseApplicationsScreen> createState() =>
      _ListLocalDrivingLicenseApplicationsScreenState();
}

class _ListLocalDrivingLicenseApplicationsScreenState
    extends State<ListLocalDrivingLicenseApplicationsScreen> {
  static const Map<String, String> _columnMap = {
    'L.D.L.ApplicationID': 'L.D.L.Application ID',
    'DrivingClass': 'Driving Class',
    'NationalNo': 'National No',
    'FullName': 'Full Name',
    'ApplicationDate': 'Application Date',
    'PassedTests': 'Passed Tests',
    'Status': 'Status',
  };

  ListLocalDLAppDataSource? _dataSource;
  List<LocalDrivingLicenseApplicationListItemEntity> _currentItems = const [];

  ListLocalDLAppDataSource _resolveDataSource(
    List<LocalDrivingLicenseApplicationListItemEntity> items,
  ) {
    _currentItems = items;
    final currentSource = _dataSource;
    if (currentSource == null) {
      final created = ListLocalDLAppDataSource(localDLAppList: items);
      _dataSource = created;
      return created;
    }

    // currentSource.updateData(items);
    return currentSource;
  }

  @override
  void dispose() {
    _dataSource?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Local Driving License Applications',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isShortHeight = constraints.maxHeight < 550;
            return Padding(
              padding: EdgeInsets.all(isShortHeight ? 6 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LocalDrivingLicenseApplicationFilter(),
                  SizedBox(height: isShortHeight ? 6 : 10),
                  Expanded(
                    child:
                        BlocBuilder<
                          LocalDrivingLicenseApplicationsListScreenCubit,
                          LocalDrivingLicenseApplicationsListScreenCubitState
                        >(
                      buildWhen: (previous, current) =>
                          previous.loadLocalAppStatus !=
                              current.loadLocalAppStatus ||
                          previous.applicationsList !=
                              current.applicationsList ||
                          previous.filteredApplicationsList !=
                              current.filteredApplicationsList ||
                          previous.localAppFilterType !=
                              current.localAppFilterType ||
                          previous.filterValue != current.filterValue,
                      builder: (context, state) {
                        if (state.loadLocalAppStatus.isLoading) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: colorScheme.primary,
                            ),
                          );
                        }

                        if (state.loadLocalAppStatus.isFailure) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                state.errorMessage ?? 'Something went wrong',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyLarge(context)
                                    .copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.error,
                                    ),
                              ),
                            ),
                          );
                        }

                        final lDLAppList = state.hasNoFiltered
                            ? state.applicationsList
                            : state.filteredApplicationsList;

                        if (lDLAppList.isEmpty) {
                          final emptyMessage = state.filterValue.isEmpty
                              ? 'No Local Driving License Applications Found.'
                              : 'No Applications Found For "${state.filterValue}"';

                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                emptyMessage,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium(context)
                                    .copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          );
                        }

                        final dataSource = _resolveDataSource(lDLAppList);

                        return SfDataGrid(
                          source: dataSource,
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
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            color: colorScheme.surfaceContainerLow,
                            child: Text(
                              'Showing ${lDLAppList.length} of ${state.applicationsList.length} Records',
                              style: AppTextStyles.labelLarge(context).copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          onCellTap: (details) =>
                              _handleSecondaryTap(context, details),
                          onCellSecondaryTap: (details) =>
                              _handleSecondaryTap(context, details),
                          columns: _buildGridColumns(context),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleSecondaryTap(
    BuildContext context,
    DataGridCellTapDetails details,
  ) async {
    final rowIndex = details.rowColumnIndex.rowIndex;
    if (rowIndex <= 0 || rowIndex > _currentItems.length) return;

    final selectedApp = _currentItems[rowIndex - 1];
    final cubit = context
        .read<LocalDrivingLicenseApplicationsListScreenCubit>();

    await cubit.getLocalApplicationMenuPermissions(
      localDLAppItemEntity: selectedApp,
    );

    if (!context.mounted) return;

    final permissions = cubit.state.permissionsMenu;
    if (permissions == null) return;

    final selectedAction = await context.showLocalAppContextMenu(
      details.globalPosition,
      permissions: permissions,
    );

    if (selectedAction == null || !context.mounted) return;

    final isSuccess = await handleLocalAppMenuAction(
      context,
      action: selectedAction,
      localApplicationId: selectedApp.localDrLiAppViewId,
      personId: selectedApp.personId,
    );

    if (isSuccess && context.mounted) {
      await cubit.getAllLocalDrivingLicenseApplications();
    }
  }

  List<GridColumn> _buildGridColumns(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final headerStyle = AppTextStyles.labelLarge(
      context,
    ).copyWith(fontWeight: FontWeight.w700, color: colorScheme.onSurface);

    return [
      for (final MapEntry(:key, :value) in _columnMap.entries)
        GridColumn(
          columnName: key,
          label: Container(
            padding: const EdgeInsets.all(8.0),
            alignment: Alignment.center,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: headerStyle,
            ),
          ),
        ),
    ];
  }
}
