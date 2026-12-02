import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class InfoTileWidget extends StatelessWidget {
  const InfoTileWidget({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.wide = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool wide;

  static const double _standardTileWidth = 200;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double effectiveWidth = wide
            ? double.infinity
            : constraints.hasBoundedWidth &&
                  constraints.maxWidth < _standardTileWidth
            ? constraints.maxWidth
            : _standardTileWidth;

        return Container(
          width: effectiveWidth,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.7),
              width: 0.7,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall(
                  context,
                ).copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? colorScheme.onSurface,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
