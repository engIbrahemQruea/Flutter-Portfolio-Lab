import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:material_ui/material_ui.dart';

class ReplacementTypeSelector extends StatelessWidget {
  const ReplacementTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final IssueReason selected;
  final ValueChanged<IssueReason> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Replacement Reason',
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(fontWeight: FontWeight.w700, color: colorScheme.onSurface),
        ),
        verticalSpace(8),
        LayoutBuilder(
          builder: (context, constraints) {
            const double spacing = 10;
            final bool useTwoColumns = constraints.maxWidth >= 460;
            final double cardWidth = useTwoColumns
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _ReplacementReasonCard(
                    reason: IssueReason.replacementForDamaged,
                    isSelected: selected == IssueReason.replacementForDamaged,
                    icon: Icons.broken_image_outlined,
                    label: 'Replacement For Damaged',
                    description: 'License is damaged or broken',
                    onTap: () => onChanged(IssueReason.replacementForDamaged),
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _ReplacementReasonCard(
                    reason: IssueReason.replacementForLost,
                    isSelected: selected == IssueReason.replacementForLost,
                    icon: Icons.search_off,
                    label: 'Replacement For Lost',
                    description: 'License is lost or stolen',
                    onTap: () => onChanged(IssueReason.replacementForLost),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ReplacementReasonCard extends StatelessWidget {
  const _ReplacementReasonCard({
    required this.reason,
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  final IssueReason reason;
  final bool isSelected;
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final backgroundColor = isSelected
        ? colorScheme.primaryContainer.withValues(alpha: 0.45)
        : colorScheme.surfaceContainerLow;
    final borderColor = isSelected
        ? colorScheme.primary
        : colorScheme.outlineVariant;
    final accentColor = isSelected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 30, color: accentColor),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleSmall(context).copyWith(
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall(
                    context,
                  ).copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
