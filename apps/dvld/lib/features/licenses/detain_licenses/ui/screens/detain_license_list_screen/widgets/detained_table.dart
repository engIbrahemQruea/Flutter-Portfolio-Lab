import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/detain_licenses/domain/entities/read_entity/detain_license_item_entity.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_list_screen/widgets/detained_licenses_list_enums.dart';
import 'package:material_ui/material_ui.dart';

class DetainedTable extends StatelessWidget {
  const DetainedTable({
    super.key,
    required this.entries,
    required this.onAction,
  });

  final List<DetainLicenseItemEntity> entries;
  final void Function(DetainLicenseItemEntity, DetainedRowAction) onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final metaStyle = AppTextStyles.bodySmall(context).copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: entries.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        thickness: 0.8,
        color: colorScheme.outlineVariant,
      ),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final canRelease = !entry.isReleased;
        final releaseActionColor = canRelease
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant.withValues(alpha: 0.45);

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          leading: StatusIcon(isReleased: entry.isReleased),
          title: Text(
            entry.fullName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleSmall(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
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
                      'National No: ${entry.nationalNo}',
                      style: metaStyle,
                    ),
                  ],
                ),
                Text(
                  'Detain ID: ${entry.detainID}  •  License ID: ${entry.licenseID}  •  Fine Fees: ${entry.fineFees}',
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
              ReleaseBadge(
                isReleased: entry.isReleased,
                releaseDate: entry.releaseDate,
              ),
              PopupMenuButton<DetainedRowAction>(
                tooltip: 'Actions',
                icon: Icon(
                  Icons.more_vert,
                  color: colorScheme.onSurfaceVariant,
                ),
                onSelected: (action) => onAction(entry, action),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: DetainedRowAction.personDetails,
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
                    value: DetainedRowAction.licenseDetails,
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
                    value: DetainedRowAction.licenseHistory,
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
                  PopupMenuItem(
                    value: DetainedRowAction.release,
                    enabled: canRelease,
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_open,
                          size: 20,
                          color: releaseActionColor,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Release Detained License',
                          style: AppTextStyles.bodyMedium(context).copyWith(
                            color: canRelease ? null : releaseActionColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          onTap: () => onAction(entry, DetainedRowAction.licenseDetails),
        );
      },
    );
  }
}

class ReleaseBadge extends StatelessWidget {
  const ReleaseBadge({
    super.key,
    required this.isReleased,
    required this.releaseDate,
  });

  final bool isReleased;
  final DateTime? releaseDate;

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final statusColor = isReleased ? semantic.success : semantic.error;
    final formattedReleaseDate = releaseDate?.toFormattedDate;
    final badgeText = !isReleased
        ? 'Detained'
        : (formattedReleaseDate != null && formattedReleaseDate.isNotEmpty
              ? 'Released ($formattedReleaseDate)'
              : 'Released');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Text(
        badgeText,
        style: AppTextStyles.labelSmall(context).copyWith(
          color: statusColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.isReleased});

  final bool isReleased;

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final statusColor = isReleased ? semantic.success : semantic.error;

    return CircleAvatar(
      backgroundColor: statusColor.withValues(alpha: 0.14),
      child: Icon(
        isReleased ? Icons.lock_open : Icons.lock_outline,
        size: 20,
        color: statusColor,
      ),
    );
  }
}