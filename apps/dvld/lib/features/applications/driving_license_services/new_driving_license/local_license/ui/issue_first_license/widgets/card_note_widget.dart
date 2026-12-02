import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/issue_first_license/logic/issue_first_license_cubit/issue_first_license_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CardNoteWidget extends StatelessWidget {
  const CardNoteWidget({super.key});

  static const int _maxNoteLength = 500;
  static const int _noteLines = 3;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<IssueFirstLicenseCubit>();

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, top: 14),
            child: Text(
              'Notes',
              style: AppTextStyles.titleSmall(context).copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 2, 15, 14),
            child: AppTextField(
              label: 'Notes',
              hintText: 'Enter Notes here ...',
              maxLines: _noteLines,
              maxLength: _maxNoteLength,
              onChanged: cubit.changeNote,
            ),
          ),
        ],
      ),
    );
  }
}
