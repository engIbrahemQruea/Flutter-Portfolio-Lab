import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/test_appointments/ui/widgets/menu_test_appointment/test_appointment_menu_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';

extension TestAppointmentContextMenuX on BuildContext {
  Future<TestAppointmentMenuAction?> showTestAppointmentContextMenu(
    Offset position, {
    bool isLocked = false,
  }) async {
    final colorScheme = Theme.of(this).colorScheme;
    final semantic =
        Theme.of(this).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final entries = <ContextMenuEntry<TestAppointmentMenuAction>>[
      MenuHeader(text: 'Test Appointment Menu'),
      MenuItem<TestAppointmentMenuAction>(
        label: Text(
          TestAppointmentMenuAction.editApp.label,
          style: AppTextStyles.bodyMedium(
            this,
          ).copyWith(color: colorScheme.onSurface),
        ),
        value: TestAppointmentMenuAction.editApp,
        icon: Icon(
          Icons.edit_calendar_outlined,
          size: 20,
          color: colorScheme.primary,
        ),
      ),
      const MenuDivider(),
      MenuItem<TestAppointmentMenuAction>(
        enabled: !isLocked,
        label: Text(
          TestAppointmentMenuAction.takeTest.label,
          style: AppTextStyles.bodyMedium(this).copyWith(
            color: isLocked
                ? colorScheme.onSurface.withValues(alpha: 0.38)
                : colorScheme.onSurface,
          ),
        ),
        value: TestAppointmentMenuAction.takeTest,
        icon: Icon(
          Icons.assignment_turned_in_outlined,
          size: 20,
          color: semantic.success,
        ),
      ),
    ];

    final contextMenu = ContextMenu<TestAppointmentMenuAction>(
      entries: entries,
      position: position,
      padding: const EdgeInsets.all(8),
      boxDecoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
    );

    return showContextMenu<TestAppointmentMenuAction>(
      this,
      contextMenu: contextMenu,
    );
  }
}

Future<bool> handleTestAppointmentMenuAction(
  BuildContext context,
  TestAppointmentMenuAction action,
  int testAppointmentId,
  int? localDrLiApplicationId,
  ScheduleTestType testType,
) async {
  switch (action) {
    case TestAppointmentMenuAction.editApp:
      if (localDrLiApplicationId == null) return false;
      final result = await context.pushNamed<bool>(
        DRoutes.scheduleTestWidgetScreen,
        extra: testType,
        queryParameters: {
          'localDrLiApplicationId': localDrLiApplicationId.toString(),
          'testAppointmentId': testAppointmentId.toString(),
        },
      );
      return result ?? false;

    case TestAppointmentMenuAction.takeTest:
      final result = await context.pushNamed<bool>(
        DRoutes.takeTestScreen,
        queryParameters: {'testAppointmentId': testAppointmentId.toString()},
      );
      return result ?? false;
  }
}
