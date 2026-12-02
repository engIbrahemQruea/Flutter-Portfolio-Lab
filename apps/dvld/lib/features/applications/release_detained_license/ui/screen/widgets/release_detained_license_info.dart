import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/features/applications/release_detained_license/domain/entities/release_detained_license_read_entity.dart';
import 'package:dvld/features/applications/release_detained_license/ui/logic/release_detained_license_cubit/release_detained_license_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReleaseDetainedLicenseInfo extends StatelessWidget {
  const ReleaseDetainedLicenseInfo({super.key});

  static const String _missingValue = 'N/A';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final releaseCubit = context.read<ReleaseDetainedLicenseCubit>();

    return BlocBuilder<
      ReleaseDetainedLicenseCubit,
      ReleaseDetainedLicenseCubitState
    >(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final bool isSuccess = state is ReleaseDetainedLicenseCubitSuccess;
        final bool isProcessing =
            state is ReleaseDetainedLicenseCubitProcessing;

        final ReleaseDetainedLicenseCubitLoaded? loadedState = switch (state) {
          ReleaseDetainedLicenseCubitLoaded() => state,
          ReleaseDetainedLicenseCubitProcessing(:final releaseDetLiPrevState) =>
            releaseDetLiPrevState,
          ReleaseDetainedLicenseCubitSuccess(:final releaseDetLiPrevState) =>
            releaseDetLiPrevState,
          _ => null,
        };

        final bool canRelease = switch (state) {
          ReleaseDetainedLicenseCubitLoaded(:final canRelease) =>
            canRelease && !isProcessing && !isSuccess,
          _ => false,
        };

        final int? releasedApplicationId = switch (state) {
          ReleaseDetainedLicenseCubitSuccess(:final applicationID) =>
            applicationID,
          _ => null,
        };

        final ReleaseDetainedLicenseReadEntity? entity =
            loadedState?.releaseDetLiReadEntity;
        final detain = entity?.detainLicensesEntity;
        final int? licenseId = detain?.licenseID;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Card(
              elevation: 2,
              color: colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detain Info',
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const double spacing = 15;
                        final double itemWidth = constraints.maxWidth < 520
                            ? constraints.maxWidth
                            : (constraints.maxWidth - spacing) / 2;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Detain ID',
                                valueColor: detain?.detainLicenseID != null
                                    ? semantic.success
                                    : null,
                                value:
                                    detain?.detainLicenseID?.toString() ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'License ID',
                                value: licenseId?.toString() ?? _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Detain Date',
                                value:
                                    detain?.detainDate.toFormattedDate ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Created By User',
                                value:
                                    entity?.userEntity.userName ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Application Fees',
                                value:
                                    entity
                                        ?.applicationTypeEntity
                                        .applicationTypeFees
                                        .toString() ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Fine Fees',
                                value:
                                    detain?.fineFees.toString() ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Total Fees',
                                value:
                                    entity?.totalFees.toString() ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Application ID',
                                valueColor: releasedApplicationId != null
                                    ? semantic.success
                                    : null,
                                value:
                                    releasedApplicationId?.toString() ??
                                    _missingValue,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    verticalSpace(6),
                  ],
                ),
              ),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: isSuccess && licenseId != null
                      ? () {
                          context.pushNamed<bool>(
                            DRoutes.showLicenseInfoScreen,
                            queryParameters: {
                              'localDrLiApplicationId': '0',
                              'licenseId': licenseId.toString(),
                            },
                          );
                        }
                      : null,
                  child: const Text('Show License Info'),
                ),
                TextButton(
                  onPressed: () {
                    AppDialogs.showWarning(
                      context: context,
                      title: 'Note',
                      message: 'Under Development',
                      buttonText: 'OK',
                    );
                  },
                  child: const Text('Show License History'),
                ),
                horizontalSpace(4),
                AppButton.icon(
                  label: 'Close',
                  icon: Icon(Icons.close, size: 20, color: semantic.error),
                  onPressed: () {
                    if (!isProcessing && context.canPop()) {
                      context.pop(isSuccess);
                    }
                  },
                ),
                AppButton.custom(
                  label: 'Release',
                  loading: isProcessing,
                  icon: isProcessing
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : Icon(
                          Icons.save,
                          size: 20,
                          color: colorScheme.onPrimary,
                        ),
                  onPressed: canRelease
                      ? () async {
                          final confirm = await AppDialogs.showConfirmation(
                            context: context,
                            title: 'Confirm',
                            cancelText: 'Cancel',
                            confirmText: 'Confirm Release License',
                            message:
                                'Are you sure you want to release this detained license?',
                          );
                          if (confirm != true || !context.mounted) return;

                          releaseCubit.releaseDetainedLicense();
                        }
                      : null,
                ),
              ],
            ),
            verticalSpace(4),
          ],
        );
      },
    );
  }
}
