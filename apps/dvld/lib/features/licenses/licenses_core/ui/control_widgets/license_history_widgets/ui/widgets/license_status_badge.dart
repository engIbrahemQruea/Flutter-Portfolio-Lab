import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class LicenseStatusBadge extends StatelessWidget {
  const LicenseStatusBadge({
    super.key,
    required this.isActive,
    required this.isExpired,
  });

  final bool isActive;
  final bool isExpired;

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final (label, color, icon) = switch ((isActive, isExpired)) {
      (false, _) => ('Not Active', semantic.error, Icons.cancel_outlined),
      (true, true) => ('Expired', semantic.warning, Icons.schedule_outlined),
      (true, false) => ('Active', semantic.success, Icons.check_circle_outline),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall(
              context,
            ).copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
