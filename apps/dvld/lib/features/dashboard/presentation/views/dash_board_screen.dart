import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/theming/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SubMenuItem {
  const SubMenuItem({
    required this.title,
    required this.icon,
    this.route,
    this.children,
  });

  final String title;
  final IconData icon;
  final String? route;
  final List<SubMenuItem>? children;
}

const List<SubMenuItem> applicationsSubMenu = [
  SubMenuItem(
    title: 'Driving Licenses Services',
    icon: Icons.badge_outlined,
    children: [
      SubMenuItem(
        title: 'New Driving License',
        icon: Icons.add_circle_outline,
        children: [
          SubMenuItem(
            title: 'Local License',
            icon: Icons.circle,
            route: DRoutes.addUpdateLocalDrLiApplicationsScreen,
          ),
          SubMenuItem(
            title: 'International License',
            icon: Icons.circle,
            route: DRoutes.newInternationalLicenseScreen,
          ),
        ],
      ),
      SubMenuItem(
        title: 'Renew Driving License',
        icon: Icons.autorenew,
        route: DRoutes.renewLicenseAppScreen,
      ),
      SubMenuItem(
        title: 'Replacement for Lost/Damaged',
        icon: Icons.find_replace,
        route: DRoutes.replaceLicenseAppScreen,
      ),
      SubMenuItem(
        title: 'Release Detained License',
        icon: Icons.lock_open,
        route: DRoutes.releaseDetainedLicenseScreen,
      ),
      SubMenuItem(
        title: 'Retake Test',
        icon: Icons.refresh,
        route: DRoutes.listLocalDrLiApplicationsScreen,
      ),
    ],
  ),
  SubMenuItem(
    title: 'Manage Applications',
    icon: Icons.folder_open_outlined,
    children: [
      SubMenuItem(
        title: 'Local Driving License',
        icon: Icons.circle,
        route: DRoutes.listLocalDrLiApplicationsScreen,
      ),
      SubMenuItem(
        title: 'International License',
        icon: Icons.circle,
        route: DRoutes.internationalLicenseListScreen,
      ),
    ],
  ),
  SubMenuItem(
    title: 'Detain Licenses',
    icon: Icons.pan_tool_outlined,
    children: [
      SubMenuItem(
        title: 'Manage Detained Licenses',
        icon: Icons.circle,
        route: DRoutes.listDetainedLicensesScreen,
      ),
      SubMenuItem(
        title: 'Detain License',
        icon: Icons.circle,
        route: DRoutes.detainLicenseScreen,
      ),
      SubMenuItem(
        title: 'Release Detained License',
        icon: Icons.circle,
        route: DRoutes.releaseDetainedLicenseScreen,
      ),
    ],
  ),
  SubMenuItem(
    title: 'Manage Application Types',
    icon: Icons.category_outlined,
    route: DRoutes.applicationTypes,
  ),
  SubMenuItem(
    title: 'Manage Test Types',
    icon: Icons.checklist_outlined,
    route: DRoutes.testTypesScreen,
  ),
];

// ============================================================
// DASHBOARD WITH FLOATING PANEL
// ============================================================

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const double _railOffset = 92;
  static const double _panelWidth = 236;
  static const double _panelLeftMargin = 4;

  int get _currentIndex => widget.navigationShell.currentIndex;

  bool _isPanelOpen = false;
  final Set<String> _expandedKeys = {};

  void _onMainTap(int index) {
    setState(() {
      _isPanelOpen = index == 1 ? !_isPanelOpen : false;
    });
    widget.navigationShell.goBranch(index);
  }

  String _itemKey(SubMenuItem item, int level) => '$level:${item.title}';

  void _toggleExpand(String key) {
    setState(() {
      if (!_expandedKeys.remove(key)) {
        _expandedKeys.add(key);
      }
    });
  }

  void _navigateTo(String? route) {
    if (route == null) return;
    setState(() => _isPanelOpen = false);
    context.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final double panelOpenLeft = _railOffset + _panelLeftMargin;
    final double panelClosedLeft = -(_panelWidth + _panelLeftMargin + 24);
    final double scrimLeft = panelOpenLeft + _panelWidth;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Vehicle Management System',
            style: AppTextStyles.titleLarge(context),
          ),
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Applications Menu',
            icon: const Icon(Icons.menu),
            onPressed: () => setState(() => _isPanelOpen = !_isPanelOpen),
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'Change Theme') {
                  context.read<ThemeCubit>().toggleTheme();
                }
              },
              itemBuilder: (context) {
                return [
                  PopupMenuItem<String>(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(
                          Icons.settings,
                          size: 18,
                          color: colorScheme.secondaryContainer,
                        ),
                        SizedBox(width: 8),
                        Text('Settings'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'notifications',
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications,
                          size: 18,
                          color: colorScheme.secondaryContainer,
                        ),
                        SizedBox(width: 8),
                        Text('Notifications'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_pin_rounded,
                          size: 18,
                          color: colorScheme.secondaryContainer,
                        ),
                        SizedBox(width: 8),
                        Text('Profile'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout,
                          size: 18,
                          color: colorScheme.secondaryContainer,
                        ),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'Change Theme',
                    child: Row(
                      children: [
                        Icon(
                          Icons.color_lens_outlined,
                          size: 18,
                          color: colorScheme.secondaryContainer,
                        ),
                        SizedBox(width: 8),
                        Text('Dark'),
                        SizedBox(width: 8),
                        BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, themeMode) {
                            return Switch(
                              value: themeMode == ThemeMode.light,
                              onChanged: (isLight) {
                                context.read<ThemeCubit>().setThemeMode(
                                  isLight ? ThemeMode.light : ThemeMode.dark,
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        const Text('Light'),
                      ],
                    ),
                  ),
                ];
              },
            ),
            IconButton(
              tooltip: 'Settings',
              icon: Icon(Icons.settings, color: colorScheme.secondaryContainer),
              onPressed: () {},
            ),
            IconButton(
              tooltip: 'Notifications',
              icon: Icon(
                Icons.notifications,
                color: colorScheme.secondaryContainer,
              ),
              onPressed: () {},
            ),
            IconButton(
              tooltip: 'Profile',
              icon: Icon(
                Icons.person_pin_rounded,
                color: colorScheme.secondaryContainer,
              ),
              onPressed: () {},
            ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                border: Border(
                  right: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: Image.asset(
                imagePathWallPaper,
                fit: BoxFit.fill,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    border: Border(
                      right: BorderSide(color: colorScheme.outlineVariant),
                    ),
                  ),
                  child: NavigationRail(
                    selectedIndex: _currentIndex,
                    scrollable: true,
                    backgroundColor: Colors.transparent,
                    indicatorColor: colorScheme.secondaryContainer,
                    indicatorShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onDestinationSelected: _onMainTap,
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.dashboard_outlined),
                        selectedIcon: Icon(Icons.dashboard),
                        label: Text('Dashboard'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.app_registration_outlined),
                        selectedIcon: Icon(Icons.app_registration),
                        label: Text('Applications'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.people_outline),
                        selectedIcon: Icon(Icons.people),
                        label: Text('People'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.drive_eta_outlined),
                        selectedIcon: Icon(Icons.drive_eta),
                        label: Text('Drivers'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.person_outline),
                        selectedIcon: Icon(Icons.person),
                        label: Text('Users'),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: widget.navigationShell),
              ],
            ),

            if (_isPanelOpen)
              Positioned(
                top: 0,
                bottom: 0,
                left: scrimLeft,
                right: 0,
                child: GestureDetector(
                  onTap: () => setState(() => _isPanelOpen = false),
                  child: ColoredBox(
                    color: colorScheme.scrim.withValues(alpha: 0.14),
                  ),
                ),
              ),

            AnimatedPositioned(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeInOutCubic,
              left: _isPanelOpen ? panelOpenLeft : panelClosedLeft,
              top: 0,
              bottom: 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _isPanelOpen ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: !_isPanelOpen,
                  child: _buildFloatingPanel(colorScheme),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingPanel(ColorScheme colorScheme) {
    return Container(
      width: _panelWidth,
      margin: const EdgeInsetsDirectional.only(
        start: _panelLeftMargin,
        top: 6,
        bottom: 6,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.18),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.app_registration,
                    color: colorScheme.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Applications',
                    style: AppTextStyles.titleSmall(context).copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close Panel',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => setState(() => _isPanelOpen = false),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: applicationsSubMenu.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index) {
                return _buildSubMenuItem(
                  applicationsSubMenu[index],
                  0,
                  colorScheme,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubMenuItem(
    SubMenuItem item,
    int level,
    ColorScheme colorScheme,
  ) {
    final children = item.children;
    final hasChildren = children != null && children.isNotEmpty;
    final key = _itemKey(item, level);
    final isExpanded = _expandedKeys.contains(key);

    if (!hasChildren) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        child: InkWell(
          onTap: () => _navigateTo(item.route),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: 12 + (level * 14).toDouble(),
              end: 12,
              top: 9,
              bottom: 9,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: level > 0 ? 7 : 17,
                  color: level > 0
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.title,
                    style:
                        (level > 0
                                ? AppTextStyles.bodyMedium(context)
                                : AppTextStyles.labelLarge(context))
                            .copyWith(
                              fontWeight: level > 0
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          child: InkWell(
            onTap: () => _toggleExpand(key),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: EdgeInsetsDirectional.only(
                start: 12 + (level * 12).toDouble(),
                end: 12,
                top: 10,
                bottom: 10,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isExpanded
                    ? colorScheme.primaryContainer.withValues(alpha: 0.35)
                    : Colors.transparent,
              ),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    size: 17,
                    color: isExpanded
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      style: AppTextStyles.labelLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: isExpanded
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Column(
            children: [
              for (final child in children)
                _buildSubMenuItem(child, level + 1, colorScheme),
            ],
          ),
          crossFadeState: isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }
}
