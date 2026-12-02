import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_item_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/logic/detained_licenses_list_cubit/detained_licenses_list_cubit.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/widgets/detained_licenses_list_enums.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/widgets/detained_list_filter_bar.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/widgets/detained_table.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetainLicenseListScreen extends StatelessWidget {
  const DetainLicenseListScreen({super.key});

  Future<void> _openAndRefreshOnSuccess(
    BuildContext context,
    DetainedLicensesListCubit cubit,
    String routeName, {
    Map<String, String> queryParameters = const {},
  }) async {
    final result = await context.pushNamed<bool>(
      routeName,
      queryParameters: queryParameters,
    );
    if (result == true && context.mounted) {
      cubit.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final listCubit = context.read<DetainedLicensesListCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Manage Detain License',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            BlocBuilder<
              DetainedLicensesListCubit,
              DetainedLicensesListCubitState
            >(
              builder: (context, state) {
                return switch (state) {
                  DetainedLicensesListCubitLoading() => Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                  DetainedLicensesListCubitFailure(:final message) => Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium(
                          context,
                        ).copyWith(color: colorScheme.error),
                      ),
                    ),
                  ),
                  DetainedLicensesListCubitLoaded() => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: DetainedListFilterBar(
                          column: state.filterColumn,
                          textValue: state.textValue,
                          boolValue: state.boolValue,
                          onColumnChanged: listCubit.changeColumn,
                          onTextChanged: listCubit.changeTextValue,
                          onBoolChanged: listCubit.changeBoolValue,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 8,
                          spacing: 12,
                          children: [
                            Text(
                              'Total Records: ${state.recordsCount}',
                              style: AppTextStyles.bodyLarge(context).copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => _openAndRefreshOnSuccess(
                                    context,
                                    listCubit,
                                    DRoutes.detainLicenseScreen,
                                  ),
                                  icon: const Icon(
                                    Icons.lock_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Detain License'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _openAndRefreshOnSuccess(
                                    context,
                                    listCubit,
                                    DRoutes.releaseDetainedLicenseScreen,
                                  ),
                                  icon: const Icon(Icons.lock_open, size: 18),
                                  label: const Text('Release License'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: state.filtered.isEmpty
                            ? Center(
                                child: Text(
                                  'No records found for filter',
                                  style: AppTextStyles.bodyMedium(context)
                                      .copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              )
                            : DetainedTable(
                                key: const PageStorageKey<String>(
                                  'detained_licenses_table',
                                ),
                                entries: state.filtered,
                                onAction: (entry, action) => _onRowAction(
                                  context,
                                  listCubit,
                                  entry,
                                  action,
                                ),
                              ),
                      ),
                    ],
                  ),
                  _ => const SizedBox.shrink(),
                };
              },
            ),
      ),
    );
  }

  void _onRowAction(
    BuildContext context,
    DetainedLicensesListCubit cubit,
    DetainLicenseItemEntity entry,
    DetainedRowAction action,
  ) {
    switch (action) {
      case DetainedRowAction.personDetails:
        context.pushNamed(
          DRoutes.personDetailsScreen,
          queryParameters: {'personId': entry.personID.toString()},
        );
      case DetainedRowAction.licenseDetails:
        context.pushNamed(
          DRoutes.showLicenseInfoScreen,
          queryParameters: {
            'localDrLiApplicationId': '0',
            'licenseId': entry.licenseID.toString(),
          },
        );
      case DetainedRowAction.licenseHistory:
        context.pushNamed(
          DRoutes.showPersonLicenseHistoryScreen,
          queryParameters: {'personId': entry.personID.toString()},
        );
      case DetainedRowAction.release:
        _openAndRefreshOnSuccess(
          context,
          cubit,
          DRoutes.releaseDetainedLicenseScreen,
          queryParameters: {'licenseId': entry.licenseID.toString()},
        );
    }
  }
}
