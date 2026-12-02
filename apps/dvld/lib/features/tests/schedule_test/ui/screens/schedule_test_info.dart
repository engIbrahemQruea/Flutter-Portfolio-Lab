// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/info_item_row_widget.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_info_entity.dart';
import 'package:dvld/features/tests/schedule_test/ui/logic/schedule_test/schedule_test_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScheduleTestInfo extends StatelessWidget {
  const ScheduleTestInfo({super.key, this.info});

  final ScheduleTestInfoEntity? info;

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _resolveMinDate(ScheduleTestInfoEntity entity) {
    final nowDay = _dateOnly(DateTime.now());
    final apptDate = entity.testAppointment?.appointmentDate;
    if (apptDate == null) return nowDay;

    final apptDay = _dateOnly(apptDate);
    return nowDay.isBefore(apptDay) ? nowDay : apptDay;
  }

  DateTime _resolveInitialDate(
    ScheduleTestInfoEntity entity,
    DateTime minDate,
  ) {
    final rawDate = entity.testAppointment?.appointmentDate ?? DateTime.now();
    final candidateDay = _dateOnly(rawDate);
    return candidateDay.isBefore(minDate) ? minDate : candidateDay;
  }

  Future<void> _onPickDate(
    BuildContext context,
    ScheduleTestInfoEntity entity,
  ) async {
    final firstDate = _resolveMinDate(entity);
    final initialDate = _resolveInitialDate(entity, firstDate);
    final lastDate = DateTime(2100, 12, 31);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null && context.mounted) {
      context.read<ScheduleTestCubit>().updateSelectedDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentInfo = info;
    final previousScreenData = currentInfo?.localApplicationDetailsReadEntity;
    final canEdit = (currentInfo?.canSchedule ?? false) && currentInfo != null;
    final displayDate =
        currentInfo?.testAppointment?.appointmentDate ?? DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        InfoItem(
          label: 'D.L.App ID',
          value:
              previousScreenData?.localApplicationEntity.localDrLiAppId
                  ?.toString() ??
              'N/A',
        ),
        InfoItem(
          label: 'D Classes',
          value: previousScreenData?.licenseClassEntity.className ?? 'N/A',
        ),
        InfoItem(
          label: 'Name',
          value: previousScreenData?.personEntity.fullName ?? 'N/A',
        ),
        InfoItem(
          label: 'Trial',
          value: currentInfo?.trialNumber?.toString() ?? 'N/A',
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              'Date:',
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            OutlinedButton.icon(
              onPressed: !canEdit
                  ? null
                  : () => _onPickDate(context, currentInfo),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                Icons.arrow_drop_down_outlined,
                size: 24,
                color: canEdit ? colorScheme.primary : colorScheme.outline,
              ),
              label: Text(
                displayDate.toFormattedDate,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: canEdit
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.38),
                ),
              ),
            ),
          ],
        ),
        InfoItem(
          label: 'Fees',
          value: currentInfo?.testFees?.toStringAsFixed(2) ?? 'N/A',
        ),
      ],
    );
  }
}
