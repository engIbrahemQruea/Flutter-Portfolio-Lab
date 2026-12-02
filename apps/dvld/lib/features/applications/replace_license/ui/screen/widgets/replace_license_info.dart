import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReplaceLicenseInfo extends StatelessWidget {
  const ReplaceLicenseInfo({super.key});

  static const String _missingValue = 'N/A';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocConsumer<ReplaceLicenseCubit, ReplaceLicenseCubitState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        switch (state) {
          case ReplaceLicenseCubitLoading():
            AppDialogs.showLoading(context: context);
          case ReplaceLicenseCubitLoaded(errorMessage: final msg):
            AppDialogs.dismiss(context);
            if (msg != null && msg.isNotEmpty) {
              AppDialogs.showWarning(
                context: context,
                title: 'Warning',
                buttonText: 'Close',
                message: msg,
              );
            }
          case ReplaceLicenseCubitFailure(errorMessage: final err):
            AppDialogs.dismiss(context);
            AppDialogs.showFailure(
              context: context,
              title: 'Failure',
              buttonText: 'Close',
              message: err,
            );
          case ReplaceLicenseCubitSuccess():
            AppDialogs.dismiss(context);
            AppDialogs.showSuccess(
              context: context,
              title: 'Success',
              message: 'License Replacement Successfully',
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        final ReplaceLicenseCubitLoaded? currentState = switch (state) {
          ReplaceLicenseCubitLoaded() => state,
          ReplaceLicenseCubitSuccess(replaceLicensePrevious: final prev) =>
            prev,
          _ => null,
        };

        final ReplaceLicenseCubitSuccess? successState = switch (state) {
          ReplaceLicenseCubitSuccess() => state,
          _ => null,
        };

        final int? newLicenseId =
            successState?.replaceLicenseResult.newLicenseId;
        final int? applicationId =
            successState?.replaceLicenseResult.applicationId;
        final String applicationFees =
            currentState?.applicationFees.toString() ?? _missingValue;
        final String oldLicenseId =
            currentState?.replaceLicenseEntity.licenseEntity.licenseID
                .toString() ??
            _missingValue;
        final String createdByUser =
            currentState?.replaceLicenseEntity.currentUserName ?? _missingValue;

        return Card(
          elevation: 2,
          color: colorScheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withValues(alpha: 0.82),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      size: 24,
                      color: colorScheme.onPrimary,
                    ),
                    horizontalSpace(10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            'Application Info For License Replacement',
                            style: AppTextStyles.titleMedium(context).copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Replaced License ID: ${newLicenseId ?? _missingValue}',
                            style: AppTextStyles.bodySmall(context).copyWith(
                              color: colorScheme.onPrimary.withValues(
                                alpha: 0.85,
                              ),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double spacing = 12;
                    final bool twoColumns = constraints.maxWidth >= 500;
                    final double itemWidth = twoColumns
                        ? (constraints.maxWidth - spacing) / 2
                        : constraints.maxWidth;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'R.L Application ID:',
                            valueColor: applicationId != null
                                ? semantic.success
                                : null,
                            value: applicationId?.toString() ?? _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Application Date:',
                            value: DateTime.now().toFormattedDate,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Application Fees:',
                            value: applicationFees,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Old License ID:',
                            value: oldLicenseId,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Created By User:',
                            value: createdByUser,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
