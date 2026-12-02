import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/logic/international_license_list_cubit/international_license_list_cubit.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/widgets/international_license_list_enums.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/widgets/international_license_list_filter_bar.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/widgets/international_license_list_table.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InternationalLicenseListScreen extends StatelessWidget {
  const InternationalLicenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final listCubit = context.read<InternationalLicenseListCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'International License Applications',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            BlocBuilder<
              InternationalLicenseListCubit,
              InternationalLicenseListCubitState
            >(
              builder: (context, state) {
                return switch (state) {
                  InternationalLicenseListCubitLoading() => Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                  InternationalLicenseListCubitFailure(:final message) =>
                    Center(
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
                  InternationalLicenseListCubitLoaded() => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: InternationalLicenseListFilterBar(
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
                          children: [
                            Text(
                              'Total Records: ${state.recordsCount}',
                              style: AppTextStyles.bodyLarge(context).copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final result = await context.pushNamed<bool>(
                                  DRoutes.newInternationalLicenseScreen,
                                );
                                if (result == true && context.mounted) {
                                  listCubit.refresh();
                                }
                              },
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add International License'),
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
                            : InternationalLicenseListTable(
                                key: const PageStorageKey<String>(
                                  'international_license_list_table',
                                ),
                                entries: state.filtered,
                                onAction: (entry, action) =>
                                    _onRowAction(context, entry, action),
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
    InternationalLicenseEntity entry,
    InternationalLicenseRowAction action,
  ) {
    switch (action) {
      case InternationalLicenseRowAction.personDetails:
        AppDialogs.showWarning(
          context: context,
          title: 'Under Development',
          buttonText: 'OK',
          message: 'Under Development',
        );
      case InternationalLicenseRowAction.licenseDetails:
        context.pushNamed(
          DRoutes.showLicenseInfoScreen,
          queryParameters: {
            'localDrLiApplicationId': '0',
            'licenseId': entry.issuedUsingLocalLicenseId.toString(),
          },
        );
      case InternationalLicenseRowAction.licenseHistory:
        AppDialogs.showWarning(
          context: context,
          title: 'Under Development',
          buttonText: 'OK',
          message: 'Under Development',
        );
    }
  }
}
