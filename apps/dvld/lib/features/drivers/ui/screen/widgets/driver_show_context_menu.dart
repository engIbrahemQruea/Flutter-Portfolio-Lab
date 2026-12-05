import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/driver_actions_menu.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:material_ui/material_ui.dart';

extension DriverContextMenuX on BuildContext {
  Future<DriverMenuAction?> showDriverContextMenu(Offset position) async {
    final entries = <ContextMenuEntry<DriverMenuAction>>[
      const MenuHeader(text: "Driver Menu"),
      MenuItem(
        //  enabled: permissions.canShowAppDetails,
        label: Text(DriverMenuAction.showPersonInfo.label),
        value: DriverMenuAction.showPersonInfo,
        icon: const Icon(Icons.person_search_outlined, color: Colors.blue),
      ),
      const MenuDivider(),
      MenuItem(
        label: Text(DriverMenuAction.showPersonLicensesHistory.label),
        // enabled: permissions.canEdit,
        value: DriverMenuAction.showPersonLicensesHistory,
        icon: const Icon(Icons.edit, color: Colors.green),
      ),
    ];

    final contextMenu = ContextMenu(
      entries: entries,
      position: position,
      padding: const EdgeInsets.all(8.0),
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
