import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/driver_actions_menu.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';

extension DriverContextMenuX on BuildContext {
  Future<DriverMenuAction?> showDriverContextMenu(Offset position) async {
    final colorScheme = Theme.of(this).colorScheme;
    final semantic =
        Theme.of(this).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final itemTextStyle = AppTextStyles.bodyMedium(
      this,
    ).copyWith(color: colorScheme.onSurface);

    final entries = <ContextMenuEntry<DriverMenuAction>>[
      const MenuHeader(text: 'Driver Menu'),
      MenuItem(
        label: Text(
          DriverMenuAction.showPersonInfo.label,
          style: itemTextStyle,
        ),
        value: DriverMenuAction.showPersonInfo,
        icon: Icon(
          Icons.person_search_outlined,
          size: 20,
          color: colorScheme.primary,
        ),
      ),
      const MenuDivider(),
      MenuItem(
        label: Text(
          DriverMenuAction.showPersonLicensesHistory.label,
          style: itemTextStyle,
        ),
        value: DriverMenuAction.showPersonLicensesHistory,
        icon: Icon(Icons.history, size: 20, color: semantic.success),
      ),
    ];

    final contextMenu = ContextMenu<DriverMenuAction>(
      entries: entries,
      position: position,
      padding: const EdgeInsets.all(8),
    );

    return showContextMenu<DriverMenuAction>(this, contextMenu: contextMenu);
  }
}

Future<bool> handleDriverMenuAction(
  BuildContext context,
  DriverMenuAction action,
  int personId,
) async {
  final personIdParam = personId.toString();

  final result = switch (action) {
    DriverMenuAction.showPersonInfo => await context.pushNamed<bool>(
      DRoutes.personDetailsScreen,
      queryParameters: {'personId': personIdParam},
    ),
    DriverMenuAction.showPersonLicensesHistory => await context.pushNamed<bool>(
      DRoutes.showPersonLicenseHistoryScreen,
      queryParameters: {'personId': personIdParam},
    ),
  };

  return result ?? false;
}
