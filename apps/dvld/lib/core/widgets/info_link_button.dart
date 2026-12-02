import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class InfoLinkButton extends StatelessWidget {
  const InfoLinkButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isEnabled = onTap != null;
    final Color activeColor = isEnabled
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.38);

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          mouseCursor: isEnabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              '$label ↗',
              style: AppTextStyles.labelLarge(context).copyWith(
                color: activeColor,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationStyle: TextDecorationStyle.dashed,
                decorationColor: activeColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
