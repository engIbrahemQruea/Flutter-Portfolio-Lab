import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/read_entity/local_license_history_entity.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/widgets/license_status_badge.dart';
import 'package:material_ui/material_ui.dart';

enum _LocalLicenseMenuAction { viewInfo }

class LocalLicensesTab extends StatelessWidget {
  const LocalLicensesTab({
    super.key,
    required this.licenses,
    required this.onShowLicenseInfo,
  });

  final List<LocalLicenseHistoryEntity> licenses;
  final void Function(int licenseId) onShowLicenseInfo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final detailStyle = AppTextStyles.bodySmall(
      context,
    ).copyWith(color: colorScheme.onSurfaceVariant);

    if (licenses.isEmpty) {
      return Center(
        child: Text(
          'No local licenses found.',
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: licenses.length,
      separatorBuilder: (_, _) =>
          Divider(height: 1, thickness: 0.8, color: colorScheme.outlineVariant),
      itemBuilder: (context, index) {
        final item = licenses[index];
        final license = item.licenseEntity;
        final licenseId = license.licenseID;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          leading: CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: const Icon(Icons.badge_outlined, size: 20),
          ),
          title: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              item.className,
              style: AppTextStyles.titleSmall(
                context,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          subtitle: Wrap(
            runSpacing: 4,
            spacing: 20,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text('License ID: ${licenseId ?? 'N/A'}', style: detailStyle),
                  Text(
                    'Application ID: ${license.applicationId}',
                    style: detailStyle,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    'Issue Date: ${license.issueDate.toFormattedDate}',
                    style: detailStyle,
                  ),
                  Text(
                    'Expiration Date: ${license.expirationDate.toFormattedDate}',
                    style: detailStyle,
                  ),
                ],
              ),
            ],
          ),
          trailing: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 6,
            spacing: 8,
            children: [
              LicenseStatusBadge(
                isActive: license.isActive,
                isExpired: item.isExpired,
              ),
              PopupMenuButton<_LocalLicenseMenuAction>(
                tooltip: 'More actions',
                icon: Icon(
                  Icons.more_vert,
                  color: colorScheme.onSurfaceVariant,
                ),
                enabled: licenseId != null,
                onSelected: (action) {
                  if (licenseId == null) return;
                  switch (action) {
                    case _LocalLicenseMenuAction.viewInfo:
                      onShowLicenseInfo(licenseId);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _LocalLicenseMenuAction.viewInfo,
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'View License Information',
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          onTap: licenseId != null ? () => onShowLicenseInfo(licenseId) : null,
        );
      },
    );
  }
}
