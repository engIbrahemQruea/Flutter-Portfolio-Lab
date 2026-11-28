import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/license_history_widgets/ui/widgets/license_status_badge.dart';
import 'package:flutter/material.dart';

enum _InternationalLicenseMenuAction { viewInfo }

class InternationalLicensesTab extends StatelessWidget {
  const InternationalLicensesTab({
    super.key,
    required this.licenses,
    required this.onShowInternationalInfo,
  });

  final List<InternationalLicenseEntity> licenses;
  final void Function(int internationalLicenseId) onShowInternationalInfo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final detailStyle = AppTextStyles.bodySmall(
      context,
    ).copyWith(color: colorScheme.onSurfaceVariant);

    if (licenses.isEmpty) {
      return Center(
        child: Text(
          'No international licenses found.',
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
        final intlId = item.internationalLicenseId;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          leading: CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: const Icon(Icons.public, size: 20),
          ),
          title: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'International License ID: ${intlId ?? 'N/A'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
                  Text(
                    'Local License ID: ${item.issuedUsingLocalLicenseId}',
                    style: detailStyle,
                  ),
                  Text(
                    'Application ID: ${item.applicationId}',
                    style: detailStyle,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    'Issue Date: ${item.issueDate.toFormattedDate}',
                    style: detailStyle,
                  ),
                  Text(
                    'Expiration Date: ${item.expirationDate.toFormattedDate}',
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
                isActive: item.isActive,
                isExpired: item.isExpiredDate,
              ),
              PopupMenuButton<_InternationalLicenseMenuAction>(
                tooltip: 'More actions',
                icon: Icon(
                  Icons.more_vert,
                  color: colorScheme.onSurfaceVariant,
                ),
                enabled: intlId != null,
                onSelected: (action) {
                  if (intlId == null) return;
                  switch (action) {
                    case _InternationalLicenseMenuAction.viewInfo:
                      onShowInternationalInfo(intlId);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _InternationalLicenseMenuAction.viewInfo,
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'View International License Information',
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          onTap: intlId != null ? () => onShowInternationalInfo(intlId) : null,
        );
      },
    );
  }
}
