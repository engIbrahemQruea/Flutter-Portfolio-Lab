import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

enum PersonMenuAction { showDetails, add, edit, delete, sendEmail, phoneCall }

Future<PersonMenuAction?> showPersonContextMenu({
  required BuildContext context,
  required DataGridCellTapDetails details,
  required int selectedPersonId,
}) {
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  final position = RelativeRect.fromRect(
    Rect.fromLTWH(details.globalPosition.dx, details.globalPosition.dy, 1, 1),
    Offset.zero & overlay.size,
  );

  final colorScheme = Theme.of(context).colorScheme;
  final semantic =
      Theme.of(context).extension<AppSemanticColors>() ??
      AppSemanticColors.light;

  PopupMenuItem<PersonMenuAction> buildItem({
    required PersonMenuAction value,
    required IconData icon,
    required Color iconColor,
    required String title,
  }) {
    return PopupMenuItem<PersonMenuAction>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          Text(
            title,
            style: AppTextStyles.bodyRegular(context).copyWith(
              color: value == PersonMenuAction.delete
                  ? semantic.error
                  : colorScheme.onSurface,
              fontWeight: value == PersonMenuAction.delete
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  return showMenu<PersonMenuAction>(
    context: context,
    position: position,
    color: colorScheme.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: semantic.border),
    ),
    elevation: 12,
    menuPadding: const EdgeInsets.all(8),
    items: [
      buildItem(
        value: PersonMenuAction.showDetails,
        icon: Icons.person_search_outlined,
        iconColor: colorScheme.primary,
        title: 'Show Details',
      ),
      PopupMenuDivider(height: 4, color: Theme.of(context).dividerColor),
      buildItem(
        value: PersonMenuAction.add,
        icon: Icons.person_add_alt_1_outlined,
        iconColor: semantic.success,
        title: 'Add New Person',
      ),
      buildItem(
        value: PersonMenuAction.edit,
        icon: Icons.edit_outlined,
        iconColor: semantic.warning,
        title: 'Edit',
      ),
      buildItem(
        value: PersonMenuAction.delete,
        icon: Icons.delete_outline_rounded,
        iconColor: semantic.error,
        title: 'Delete',
      ),
      PopupMenuDivider(height: 4, color: Theme.of(context).dividerColor),
      buildItem(
        value: PersonMenuAction.sendEmail,
        icon: Icons.mail_outline_rounded,
        iconColor: semantic.info,
        title: 'Send Email',
      ),
      buildItem(
        value: PersonMenuAction.phoneCall,
        icon: Icons.phone_enabled_outlined,
        iconColor: colorScheme.secondary,
        title: 'Phone Call',
      ),
    ],
  );
}
