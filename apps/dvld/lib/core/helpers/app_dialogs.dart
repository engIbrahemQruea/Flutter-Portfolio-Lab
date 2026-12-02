import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppDialogs {
  static AppSemanticColors _semanticOf(BuildContext context) =>
      Theme.of(context).extension<AppSemanticColors>() ??
      AppSemanticColors.light;

  static void dismiss<T>(BuildContext context, [T? result]) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop(result);
    }
  }

  static Future<void> showSuccess({
    required BuildContext context,
    required String message,
    String title = 'عملية ناجحة',
    String buttonText = 'موافق',
    VoidCallback? onPressed,
  }) {
    final semantic = _semanticOf(context);

    return _showBaseDialog<void>(
      context: context,
      title: title,
      message: message,
      icon: Icon(Icons.check_circle_rounded, color: semantic.success, size: 48),
      primaryButtonText: buttonText,
      primaryButtonColor: semantic.success,
      onPrimaryPressed: (dialogCtx) {
        dismiss(dialogCtx);
        onPressed?.call();
      },
    );
  }

  static Future<void> showFailure({
    required BuildContext context,
    required String message,
    String title = 'حدث خطأ ما',
    String buttonText = 'حاول مجدداً',
    VoidCallback? onPressed,
  }) {
    final semantic = _semanticOf(context);

    return _showBaseDialog<void>(
      context: context,
      title: title,
      message: message,
      icon: Icon(Icons.error_outline_rounded, color: semantic.error, size: 48),
      primaryButtonText: buttonText,
      primaryButtonColor: semantic.error,
      onPrimaryPressed: (dialogCtx) {
        dismiss(dialogCtx);
        onPressed?.call();
      },
    );
  }

  static Future<void> showWarning({
    required BuildContext context,
    required String message,
    String title = 'تحذير',
    String buttonText = 'فهمت',
    VoidCallback? onPressed,
  }) {
    final semantic = _semanticOf(context);

    return _showBaseDialog<void>(
      context: context,
      title: title,
      message: message,
      icon: Icon(
        Icons.warning_amber_rounded,
        color: semantic.warning,
        size: 48,
      ),
      primaryButtonText: buttonText,
      primaryButtonColor: semantic.warning,
      onPrimaryPressed: (dialogCtx) {
        dismiss(dialogCtx);
        onPressed?.call();
      },
    );
  }

  static Future<bool?> showConfirmation({
    required BuildContext context,
    required String message,
    String title = 'تأكيد الإجراء',
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
    Color? confirmColor,
    Widget? icon,
    bool isDestructive = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = _semanticOf(context);

    final effectiveColor =
        confirmColor ?? (isDestructive ? semantic.error : colorScheme.primary);

    return _showBaseDialog<bool>(
      context: context,
      title: title,
      message: message,
      icon:
          icon ??
          Icon(
            isDestructive
                ? Icons.delete_forever_rounded
                : Icons.help_outline_rounded,
            color: effectiveColor,
            size: 48,
          ),
      primaryButtonText: confirmText,
      primaryButtonColor: effectiveColor,
      onPrimaryPressed: (dialogCtx) => dismiss(dialogCtx, true),
      secondaryButtonText: cancelText,
      onSecondaryPressed: (dialogCtx) => dismiss(dialogCtx, false),
    );
  }

  static Future<void> showLoading({
    required BuildContext context,
    String message = 'جاري التحميل...',
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = _semanticOf(context);

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: semantic.border),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(context).copyWith(height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<T?> _showBaseDialog<T>({
    required BuildContext context,
    required String title,
    required String message,
    required Widget icon,
    required String primaryButtonText,
    required Color primaryButtonColor,
    required void Function(BuildContext dialogContext) onPrimaryPressed,
    String? secondaryButtonText,
    void Function(BuildContext dialogContext)? onSecondaryPressed,
    bool barrierDismissible = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = _semanticOf(context);

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: true,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: semantic.border),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyRegular(context).copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.8),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          actionsPadding: const EdgeInsets.only(
            bottom: 16,
            left: 16,
            right: 16,
          ),
          actions: [
            Row(
              children: [
                if (secondaryButtonText != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(color: semantic.border),
                      ),
                      onPressed: () => onSecondaryPressed?.call(dialogCtx),
                      child: Text(
                        secondaryButtonText,
                        style: AppTextStyles.bodyMedium(
                          context,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryButtonColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => onPrimaryPressed(dialogCtx),
                    child: Text(
                      primaryButtonText,
                      style: AppTextStyles.button(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
