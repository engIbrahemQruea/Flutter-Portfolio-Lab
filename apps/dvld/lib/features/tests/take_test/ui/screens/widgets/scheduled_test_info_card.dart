import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/info_item_row_widget.dart';
import 'package:dvld/features/tests/take_test/domain/entities/take_test_info_read_entity.dart';
import 'package:material_ui/material_ui.dart';

class ScheduledTestInfoCard extends StatelessWidget {
  const ScheduledTestInfoCard({super.key, required this.takeTestInfo});

  final TakeTestInfoReadEntity takeTestInfo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final localAppDetails = takeTestInfo.localAppDetailsReadEntity;
    final appointment = takeTestInfo.testAppointmentEntity;

    final dLAppId =
        localAppDetails.localApplicationEntity.localDrLiAppId?.toString() ??
        'N/A';
    final licenseClass = localAppDetails.licenseClassEntity.className ?? 'N/A';
    final personName = localAppDetails.personEntity.fullName ?? 'N/A';
    final trialText = takeTestInfo.trialNumber?.toString() ?? 'N/A';
    final formattedDate = appointment.appointmentDate?.toFormattedDate ?? 'N/A';
    final feesText =
        localAppDetails.applicationTypeEntity.applicationTypeFees
            ?.toStringAsFixed(2) ??
        'N/A';
    final testIdText = takeTestInfo.isTaken
        ? (appointment.testAppointmentID?.toString() ?? 'N/A')
        : 'Not Taken Yet';

    return Card(
      elevation: 4,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Scheduled Test Information',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium(context).copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Divider(height: 14, color: colorScheme.outlineVariant),
            InfoItem(label: 'D.L.App ID', value: dLAppId),
            InfoItem(label: 'D Classes', value: licenseClass),
            InfoItem(label: 'Name', value: personName),
            InfoItem(label: 'Trial', value: trialText),
            InfoItem(label: 'Date', value: formattedDate),
            InfoItem(label: 'Fees', value: feesText),
            InfoItem(label: 'Test ID', value: testIdText),
          ],
        ),
      ),
    );
  }
}
