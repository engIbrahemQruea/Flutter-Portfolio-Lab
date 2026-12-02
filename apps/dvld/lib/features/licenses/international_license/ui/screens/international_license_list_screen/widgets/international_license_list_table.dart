import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/international_license_entity.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/international_license_list_screen/widgets/international_license_list_enums.dart';
import 'package:material_ui/material_ui.dart';

class InternationalLicenseListTable extends StatelessWidget {
  const InternationalLicenseListTable({
    super.key,
    required this.entries,
    required this.onAction,
  });

  final List<InternationalLicenseEntity> entries;
  final void Function(InternationalLicenseEntity, InternationalLicenseRowAction)
  onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final metaStyle = AppTextStyles.bodySmall(
      context,
    ).copyWith(color: colorScheme.onSurfaceVariant);

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: entries.length,
      separatorBuilder: (_, _) =>
          Divider(height: 1, thickness: 0.8, color: colorScheme.outlineVariant),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final applicantName = 'Under Devlopment';
        // (entry.fullName?.trim().isNotEmpty ?? false)
        //     ? entry.fullName!.trim()
        //     : 'N/A';

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          leading: StatusIcon(isActive: entry.isActive),
          title: Text(
            applicantName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleSmall(
              context,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      size: 15,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Internal ID: ${entry.internationalLicenseId ?? 'N/A'}',
                      style: metaStyle,
                    ),
                  ],
                ),
                Text(
                  'License ID: ${entry.issuedUsingLocalLicenseId}  •  Application ID: ${entry.applicationId}  •  Driver ID: ${entry.driverId}',
                  style: metaStyle,
                ),
                Text(
                  'Issue Date: ${entry.issueDate.toFormattedDateTime}  •  Expiration Date: ${entry.expirationDate.toFormattedDateTime}',
                  style: metaStyle,
                ),
              ],
            ),
          ),
          trailing: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              ReleaseBadge(isActive: entry.isActive),
              PopupMenuButton<InternationalLicenseRowAction>(
                tooltip: 'Actions',
                icon: Icon(
                  Icons.more_vert,
                  color: colorScheme.onSurfaceVariant,
                ),
                onSelected: (action) => onAction(entry, action),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: InternationalLicenseRowAction.personDetails,
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Show Person Details',
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: InternationalLicenseRowAction.licenseDetails,
                    child: Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Show License Details',
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: InternationalLicenseRowAction.licenseHistory,
                    child: Row(
                      children: [
                        Icon(
                          Icons.history,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Show License History',
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          onTap: () =>
              onAction(entry, InternationalLicenseRowAction.licenseDetails),
        );
      },
    );
  }
}

class ReleaseBadge extends StatelessWidget {
  const ReleaseBadge({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final color = isActive ? semantic.success : semantic.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
      ),
      child: Text(
        isActive ? 'Active' : 'Not Active',
        style: AppTextStyles.labelSmall(
          context,
        ).copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final color = isActive ? semantic.success : semantic.error;

    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.14),
      child: Icon(
        isActive ? Icons.public : Icons.public_off,
        size: 20,
        color: color,
      ),
    );
  }
}
