import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/dashboard/presentation/logic/dashboard_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class DashboardOverviewScreen extends StatelessWidget {
  const DashboardOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final currentDateStr = DateFormat(
      'EEEE, MMMM d, yyyy',
    ).format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocBuilder<DashboardCubit, DashboardCubitState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.isFailure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: semantic.error,
                      ),
                      verticalSpace(12),
                      Text(
                        'Failed to load dashboard overview',
                        style: AppTextStyles.titleMedium(context),
                      ),
                      verticalSpace(8),
                      Text(
                        state.errorMessage ?? 'Unknown error occurred',
                        style: AppTextStyles.bodyMedium(
                          context,
                        ).copyWith(color: colorScheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      verticalSpace(16),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.read<DashboardCubit>().loadDashboardData(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await context.read<DashboardCubit>().loadDashboardData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Welcome Header
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer.withValues(
                          alpha: 0.85,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.dashboard_rounded,
                              size: 32,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome to DVLD System',
                                  style: AppTextStyles.titleLarge(context)
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Driver & Vehicle Licensing Department Management Console • $currentDateStr',
                                  style: AppTextStyles.bodyMedium(context)
                                      .copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (MediaQuery.sizeOf(context).width > 600)
                            ElevatedButton.icon(
                              onPressed: () => context
                                  .read<DashboardCubit>()
                                  .loadDashboardData(),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Refresh Data'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 2. Summary Cards Section
                    Text(
                      'System Statistics Overview',
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width > 1200
                            ? 6
                            : width > 900
                            ? 3
                            : width > 600
                            ? 3
                            : 2;

                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.3,
                          children: [
                            _SummaryCard(
                              title: 'Total People',
                              value: '${state.totalPeople}',
                              icon: Icons.people_alt_outlined,
                              color: colorScheme.primary,
                              onTap: () =>
                                  context.pushNamed(DRoutes.peopleScreen),
                            ),
                            _SummaryCard(
                              title: 'Applications',
                              value: '${state.totalApplications}',
                              icon: Icons.folder_open_outlined,
                              color: semantic.warning,
                              onTap: () => context.pushNamed(
                                DRoutes.listLocalDrLiApplicationsScreen,
                              ),
                            ),
                            _SummaryCard(
                              title: 'Drivers',
                              value: '${state.totalDrivers}',
                              icon: Icons.drive_eta_outlined,
                              color: semantic.success,
                              onTap: () => context.pushNamed(DRoutes.drivers),
                            ),
                            _SummaryCard(
                              title: 'Licenses',
                              value: '${state.totalLicenses}',
                              icon: Icons.badge_outlined,
                              color: colorScheme.secondary,
                              onTap: () => context.pushNamed(
                                DRoutes.internationalLicenseListScreen,
                              ),
                            ),
                            _SummaryCard(
                              title: 'Tests Conducted',
                              value: '${state.totalTests}',
                              icon: Icons.fact_check_outlined,
                              color: colorScheme.error,
                              onTap: () =>
                                  context.pushNamed(DRoutes.testTypesScreen),
                            ),
                            _SummaryCard(
                              title: 'System Users',
                              value: '${state.totalUsers}',
                              icon: Icons.person_outline_rounded,
                              color: colorScheme.tertiary,
                              onTap: () =>
                                  context.pushNamed(DRoutes.manageUsersScreen),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 32),

                    // 3. Operational Statistics Section
                    Text(
                      'Operational Statistics & Breakdowns',
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 900;
                        final child1 = _BreakdownCard(
                          title: 'Applications by Status',
                          icon: Icons.pie_chart_outline,
                          items: [
                            _BreakdownItem(
                              label: 'New (1)',
                              count: state.applicationsByStatus[1] ?? 0,
                              color: semantic.warning,
                            ),
                            _BreakdownItem(
                              label: 'Cancelled (2)',
                              count: state.applicationsByStatus[2] ?? 0,
                              color: semantic.error,
                            ),
                            _BreakdownItem(
                              label: 'Completed (3)',
                              count: state.applicationsByStatus[3] ?? 0,
                              color: semantic.success,
                            ),
                          ],
                        );
                        final child2 = _BreakdownCard(
                          title: 'Test Results (Pass vs Fail)',
                          icon: Icons.bar_chart,
                          items: [
                            _BreakdownItem(
                              label: 'Passed (1)',
                              count: state.testsByResult[1] ?? 0,
                              color: semantic.success,
                            ),
                            _BreakdownItem(
                              label: 'Failed (0)',
                              count: state.testsByResult[0] ?? 0,
                              color: semantic.error,
                            ),
                          ],
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: child1),
                              const SizedBox(width: 16),
                              Expanded(child: child2),
                            ],
                          );
                        } else {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              child1,
                              const SizedBox(height: 16),
                              child2,
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 32),

                    // 4. Recent Records Section
                    Text(
                      'Recent Applications & Licenses',
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 900;
                        final recentAppsCard = Card(
                          color: colorScheme.surfaceContainer.withValues(
                            alpha: 0.9,
                          ),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.history,
                                      size: 20,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Recent Applications',
                                      style: AppTextStyles.titleSmall(
                                        context,
                                      ).copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                if (state.recentApplications.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                      'No recent applications found.',
                                    ),
                                  )
                                else
                                  ...state.recentApplications.map(
                                    (app) => ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            colorScheme.primaryContainer,
                                        child: Text('#${app.applicationId}'),
                                      ),
                                      title: Text(
                                        'Type: ${app.applicationTypeId} • Status: ${app.applicationStatus}',
                                      ),
                                      subtitle: Text(
                                        'Date: ${app.applicationDate}',
                                      ),
                                      trailing: Text(
                                        '\$${app.paidFees.toStringAsFixed(2)}',
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );

                        final recentLicCard = Card(
                          color: colorScheme.surfaceContainer.withValues(
                            alpha: 0.9,
                          ),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.badge,
                                      size: 20,
                                      color: colorScheme.secondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Recently Issued Licenses',
                                      style: AppTextStyles.titleSmall(
                                        context,
                                      ).copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                if (state.recentLicenses.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text('No recent licenses found.'),
                                  )
                                else
                                  ...state.recentLicenses.map(
                                    (lic) => ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            colorScheme.secondaryContainer,
                                        child: Text('#${lic.licenseId}'),
                                      ),
                                      title: Text(
                                        'Driver ID: ${lic.driverId} • Class: ${lic.licenseClass}',
                                      ),
                                      subtitle: Text(
                                        'Issued: ${lic.issueDate}',
                                      ),
                                      trailing: Icon(
                                        lic.isActive
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: lic.isActive
                                            ? semantic.success
                                            : semantic.error,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: recentAppsCard),
                              const SizedBox(width: 16),
                              Expanded(child: recentLicCard),
                            ],
                          );
                        } else {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              recentAppsCard,
                              const SizedBox(height: 16),
                              recentLicCard,
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 32),

                    // 5. Quick Actions Section
                    Text(
                      'Quick Actions',
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _QuickActionButton(
                          label: 'Add Person',
                          icon: Icons.person_add_alt_1_outlined,
                          onPressed: () =>
                              context.pushNamed(DRoutes.addUpdatePeopleScreen),
                        ),
                        _QuickActionButton(
                          label: 'Manage People',
                          icon: Icons.people_outline,
                          onPressed: () =>
                              context.pushNamed(DRoutes.peopleScreen),
                        ),
                        _QuickActionButton(
                          label: 'Manage Applications',
                          icon: Icons.folder_copy_outlined,
                          onPressed: () => context.pushNamed(
                            DRoutes.listLocalDrLiApplicationsScreen,
                          ),
                        ),
                        _QuickActionButton(
                          label: 'Manage Drivers',
                          icon: Icons.drive_eta,
                          onPressed: () => context.pushNamed(DRoutes.drivers),
                        ),
                        _QuickActionButton(
                          label: 'Manage Licenses',
                          icon: Icons.badge,
                          onPressed: () => context.pushNamed(
                            DRoutes.internationalLicenseListScreen,
                          ),
                        ),
                        _QuickActionButton(
                          label: 'Manage Users',
                          icon: Icons.admin_panel_settings_outlined,
                          onPressed: () =>
                              context.pushNamed(DRoutes.manageUsersScreen),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainer.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(14),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: AppTextStyles.headlineMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: AppTextStyles.labelMedium(context).copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownItem {
  const _BreakdownItem({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<_BreakdownItem> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.surfaceContainer.withValues(alpha: 0.9),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTextStyles.titleSmall(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: item.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.label,
                        style: AppTextStyles.bodyMedium(
                          context,
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      '${item.count}',
                      style: AppTextStyles.bodyMedium(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        backgroundColor: colorScheme.surfaceContainer.withValues(alpha: 0.7),
        side: BorderSide(color: colorScheme.outlineVariant),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: colorScheme.primary),
      label: Text(
        label,
        style: AppTextStyles.bodyMedium(
          context,
        ).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
