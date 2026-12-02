import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/domain/entities/renew_license_entity.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/ui/logic/renew_license_app_cubit/renew_license_app_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppNewLicenseInfo extends StatelessWidget {
  const AppNewLicenseInfo({super.key});

  static const String _missingValue = 'N/A';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocConsumer<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        switch (state) {
          case RenewLicenseAppCubitLoading():
            AppDialogs.showLoading(context: context);
          case RenewLicenseAppCubitLoaded(:final errorMessage):
            AppDialogs.dismiss(context);
            if (errorMessage != null && errorMessage.isNotEmpty) {
              AppDialogs.showWarning(
                context: context,
                title: 'Warning',
                buttonText: 'Close',
                message: errorMessage,
              );
            }
          case RenewLicenseAppCubitFailure(:final errorMessage):
            AppDialogs.dismiss(context);
            AppDialogs.showFailure(
              context: context,
              title: 'Failure',
              buttonText: 'Close',
              message: errorMessage,
            );
          case RenewLicenseAppCubitSuccess():
            AppDialogs.dismiss(context);
            AppDialogs.showSuccess(
              context: context,
              title: 'Success',
              message: 'License Renewed Successfully',
              onPressed: () {
                if (context.mounted && context.canPop()) {
                  context.pop(true);
                }
              },
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        final RenewLicenseEntity? renewLicense = switch (state) {
          RenewLicenseAppCubitLoaded(:final renewLicenseEntity) =>
            renewLicenseEntity,
          RenewLicenseAppCubitSuccess(:final renewLicensePrevious) =>
            renewLicensePrevious.renewLicenseEntity,
          _ => null,
        };

        final int? newLicenseId = switch (state) {
          RenewLicenseAppCubitSuccess(:final renewLicensePrevious) =>
            renewLicensePrevious.renewLicenseEntity.licenseEntity.licenseID,
          _ => null,
        };

        final int? applicationId = switch (state) {
          RenewLicenseAppCubitSuccess(:final renewLicensePrevious) =>
            renewLicensePrevious.renewLicenseEntity.licenseEntity.applicationId,
          _ => renewLicense?.licenseEntity.applicationId,
        };

        final licenseEntity = renewLicense?.licenseEntity;
        final licenseClassEntity = renewLicense?.licenseClassEntity;
        final notesText = licenseEntity?.notes;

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
                            'Application New License Info',
                            style: AppTextStyles.titleMedium(context).copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Renew License ID: ${newLicenseId ?? _missingValue}',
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
                    final double itemWidth = constraints.maxWidth < 520
                        ? constraints.maxWidth
                        : (constraints.maxWidth - spacing) / 2;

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
                            label: 'Issued Date:',
                            value:
                                renewLicense?.issueDate.toFormattedDate ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Application Fees:',
                            value:
                                renewLicense?.appTypeFees.toString() ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'License Fees:',
                            value:
                                licenseClassEntity?.classFees.toString() ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Old License ID:',
                            value:
                                licenseEntity?.licenseID.toString() ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Class License ID:',
                            value:
                                licenseClassEntity?.licenseClassId.toString() ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Expiration Date:',
                            value:
                                licenseEntity?.expirationDate.toFormattedDate ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Created By User:',
                            value:
                                renewLicense?.currentUserName ?? _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Total Fees:',
                            value:
                                renewLicense?.totalFees.toString() ??
                                _missingValue,
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: InfoTileWidget(
                            label: 'Notes:',
                            value: (notesText != null && notesText.isNotEmpty)
                                ? notesText
                                : _missingValue,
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
