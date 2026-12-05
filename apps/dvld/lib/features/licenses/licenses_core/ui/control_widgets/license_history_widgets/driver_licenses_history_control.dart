import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/logic/driver_licenses_history_control_cubit/driver_licenses_history_control_cubit.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/widgets/international_licenses_tab.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/widgets/local_licenses_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DriverLicensesHistoryControl extends StatefulWidget {
  const DriverLicensesHistoryControl({super.key});

  @override
  State<DriverLicensesHistoryControl> createState() =>
      _DriverLicensesHistoryControlState();
}

class _DriverLicensesHistoryControlState
    extends State<DriverLicensesHistoryControl>
    with TickerProviderStateMixin {
  late final TabController _tabController;

  static const double _tabViewHeight = 350;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocBuilder<
      DriverLicensesHistoryControlCubit,
      DriverLicensesHistoryControlCubitState
    >(
      builder: (context, state) {
        final (localCountLabel, internationalCountLabel) = switch (state) {
          DriverLicensesHistoryControlCubitLoaded(
            :final localLicenseCount,
            :final internationalLicenseCount,
          ) =>
            (' ($localLicenseCount)', ' ($internationalLicenseCount)'),
          _ => ('', ''),
        };

        return Card(
          elevation: 2,
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.history_edu_outlined,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'License History',
                      style: AppTextStyles.titleMedium(context),
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                labelStyle: AppTextStyles.labelLarge(context),
                unselectedLabelStyle: AppTextStyles.bodyMedium(context),
                tabs: [
                  Tab(text: 'Local Licenses$localCountLabel'),
                  Tab(text: 'International Licenses$internationalCountLabel'),
                ],
              ),
              SizedBox(
                height: _tabViewHeight,
                child: switch (state) {
                  DriverLicensesHistoryControlCubitLoading() => Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                  DriverLicensesHistoryControlCubitFailure(
                    :final failureMessage,
                  ) =>
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          failureMessage,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: semantic.error),
                        ),
                      ),
                    ),
                  DriverLicensesHistoryControlCubitEmpty(:final message) =>
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ),
                  DriverLicensesHistoryControlCubitLoaded(
                    :final localLicenses,
                    :final internationalLicenses,
                  ) =>
                    TabBarView(
                      controller: _tabController,
                      children: [
                        LocalLicensesTab(
                          key: const PageStorageKey<String>(
                            'local_licenses_tab',
                          ),
                          licenses: localLicenses,
                          onShowLicenseInfo: (licenseID) async {
                            await context.pushNamed<bool>(
                              DRoutes.showLicenseInfoScreen,
                              queryParameters: {
                                'localDrLiApplicationId': '0',
                                'licenseId': licenseID.toString(),
                              },
                            );
                          },
                        ),
                        InternationalLicensesTab(
                          key: const PageStorageKey<String>(
                            'international_licenses_tab',
                          ),
                          licenses: internationalLicenses,
                          onShowInternationalInfo: (internationalLicenseId) {},
                        ),
                      ],
                    ),
                  _ => Center(
                    child: Text(
                      'Select a person to view license history',
                      style: AppTextStyles.bodyMedium(
                        context,
                      ).copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
