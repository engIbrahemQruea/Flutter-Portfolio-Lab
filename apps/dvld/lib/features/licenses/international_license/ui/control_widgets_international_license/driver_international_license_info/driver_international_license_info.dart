import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/core/widgets/person_avatar.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/international_license_details_read_entity.dart';
import 'package:material_ui/material_ui.dart';

class DriverInternationalLicenseInfo extends StatelessWidget {
  const DriverInternationalLicenseInfo({
    super.key,
    this.internationalLicenseDetails,
  });

  final InternationalLicenseDetailsReadEntity? internationalLicenseDetails;

  static const String _missingValue = 'N/A';

  String _formatGender(int? gender) => switch (gender) {
    0 => 'Male',
    1 => 'Female',
    _ => _missingValue,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final internationalLicense =
        internationalLicenseDetails?.internationalLicenseEntity;
    final licenseDetails = internationalLicenseDetails?.licenseDetailsEntity;

    final isExpired =
        (internationalLicense?.isExpiredDate ?? false) ||
        (licenseDetails?.isExpired ?? false);

    final headerColors = isExpired
        ? [semantic.error, semantic.error.withValues(alpha: 0.78)]
        : [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)];

    final expiryColor = internationalLicense == null
        ? null
        : (internationalLicense.isExpiredDate
              ? semantic.error
              : semantic.success);

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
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
                        'Driver International License Information',
                        style: AppTextStyles.titleMedium(context).copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'International License ID: ${internationalLicense?.internationalLicenseId ?? _missingValue}',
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PersonAvatar(
                  imagePath: licenseDetails?.imagePath,
                  gender: licenseDetails?.gender,
                ),
                horizontalSpace(16),
                Expanded(
                  child: Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      InfoTileWidget(
                        label: 'Name',
                        value: licenseDetails?.fullName ?? _missingValue,
                        wide: true,
                      ),
                      InfoTileWidget(
                        label: 'License ID',
                        value:
                            internationalLicense?.issuedUsingLocalLicenseId
                                .toString() ??
                            _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'Driver ID',
                        value:
                            internationalLicense?.driverId.toString() ??
                            _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'National No',
                        value: licenseDetails?.nationalNo ?? _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'Issued Date',
                        value:
                            internationalLicense?.issueDate.toFormattedDate ??
                            _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'Expiry Date',
                        valueColor: expiryColor,
                        value:
                            internationalLicense
                                ?.expirationDate
                                .toFormattedDate ??
                            _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'Gender',
                        value: _formatGender(licenseDetails?.gender),
                      ),
                      InfoTileWidget(
                        label: 'Date Of Birth',
                        value:
                            licenseDetails?.dateOfBirth.toFormattedDate ??
                            _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'Application ID',
                        value:
                            internationalLicense?.applicationId.toString() ??
                            _missingValue,
                      ),
                      InfoTileWidget(
                        label: 'Is Active',
                        value: internationalLicense == null
                            ? _missingValue
                            : (internationalLicense.isActive
                                  ? 'Active'
                                  : 'Not Active'),
                        valueColor: internationalLicense == null
                            ? null
                            : (internationalLicense.isActive
                                  ? semantic.success
                                  : colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
