import 'dart:io';

import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info/widgets/status_pill_widget.dart';
import 'package:material_ui/material_ui.dart';

class DriverLicenseInfo extends StatelessWidget {
  const DriverLicenseInfo({super.key, required this.licenseDetails});

  final LicenseDetailsEntity licenseDetails;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final headerColors = licenseDetails.isExpired
        ? [semantic.error, semantic.error.withValues(alpha: 0.78)]
        : [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)];

    final rawImagePath = licenseDetails.imagePath;
    final hasImage = rawImagePath != null && rawImagePath.trim().isNotEmpty;
    final notesText = (licenseDetails.notes?.trim().isNotEmpty ?? false)
        ? licenseDetails.notes!.trim()
        : 'None';

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: headerColors,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.badge, color: colorScheme.onPrimary),
                horizontalSpace(8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        'Driver License Information',
                        style: AppTextStyles.titleMedium(context).copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'License ID: ${licenseDetails.licenseID ?? 'N/A'}',
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: colorScheme.onPrimary.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;
                final imageColumn = Column(
                  children: [
                    Container(
                      width: 96,
                      height: 112,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colorScheme.outlineVariant,
                          width: 0.8,
                        ),
                      ),
                      child: hasImage
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(
                                File(rawImagePath),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.broken_image,
                                  size: 42,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.person,
                              size: 40,
                              color: colorScheme.onPrimaryContainer,
                            ),
                    ),
                    verticalSpace(14),
                    StatusPillWidget(
                      text: licenseDetails.isActive
                          ? 'Is Active'
                          : 'Not Active',
                      ok: licenseDetails.isActive,
                    ),
                  ],
                );

                final tilesWrap = Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    InfoTileWidget(
                      label: 'Class',
                      value: licenseDetails.className,
                      wide: isMobile,
                    ),
                    InfoTileWidget(
                      label: 'Name',
                      value: licenseDetails.fullName,
                      wide: true,
                    ),
                    InfoTileWidget(
                      label: 'Driver ID',
                      value: licenseDetails.driverID.toString(),
                    ),
                    InfoTileWidget(
                      label: 'National No',
                      value: licenseDetails.nationalNo,
                    ),
                    InfoTileWidget(
                      label: 'Issued Date',
                      value: licenseDetails.issueDate.toFormattedDate,
                    ),
                    InfoTileWidget(
                      label: 'Expiry Date',
                      value: licenseDetails.expirationDate.toFormattedDate,
                    ),
                    InfoTileWidget(
                      label: 'Gender',
                      value: licenseDetails.gender == 0 ? 'Male' : 'Female',
                    ),
                    InfoTileWidget(
                      label: 'Date Of Birth',
                      value: licenseDetails.dateOfBirth.toFormattedDate,
                    ),
                    InfoTileWidget(
                      label: 'Issue Reason',
                      value: IssueReason.fromValue(
                        licenseDetails.issueReason,
                      ).name,
                    ),
                    InfoTileWidget(label: 'Note', value: notesText),
                    InfoTileWidget(
                      label: 'Is Detained',
                      value: licenseDetails.isDetained == true ? 'Yes' : 'No',
                    ),
                  ],
                );

                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      imageColumn,
                      verticalSpace(16),
                      tilesWrap,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    imageColumn,
                    horizontalSpace(16),
                    Expanded(child: tilesWrap),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
