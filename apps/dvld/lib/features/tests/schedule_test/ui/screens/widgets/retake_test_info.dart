// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/widgets/info_item_row_widget.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_info_entity.dart';
import 'package:material_ui/material_ui.dart';

class RetakeTestInfo extends StatelessWidget {
  const RetakeTestInfo({super.key, this.info});

  final ScheduleTestInfoEntity? info;

  @override
  Widget build(BuildContext context) {
    final currentInfo = info;
    final isRetake =
        currentInfo?.scheduleTestCreationMode ==
        ScheduleTestCreationMode.retake;

    final retakeAppIdText =
        currentInfo?.testAppointment?.retakeTestApplicationID?.toString() ??
        'N/A';
    final totalFeesText = currentInfo?.totalFees?.toStringAsFixed(2) ?? 'N/A';
    final retakeFeesText = currentInfo?.retakeFees?.toStringAsFixed(2) ?? 'N/A';

    return IgnorePointer(
      ignoring: !isRetake,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isRetake ? 1.0 : 0.5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            InfoItem(label: 'R Test App ID', value: retakeAppIdText),
            InfoItem(label: 'Total Fees', value: totalFeesText),
            InfoItem(label: 'R App Fees', value: retakeFeesText),
          ],
        ),
      ),
    );
  }
}
