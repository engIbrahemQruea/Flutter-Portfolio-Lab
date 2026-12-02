import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.autoFocus,
    this.validator,
    this.keyboardType,
    this.inputFormatter,
    this.textInputAction,
    this.prefixIcon,
    this.hintText,
    this.obscureText = false,
    this.autofillHints,
    this.onFieldSubmitted,
    this.isValid,
    this.isChecking,
    this.isEnabled = true,
    this.isReadOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.onTap,
    this.onChanged,
    this.asyncValidator,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool? autoFocus;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatter;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final IconData? prefixIcon;
  final String? hintText;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final void Function(String)? onFieldSubmitted;
  final bool? isValid;
  final bool? isChecking;
  final bool? isEnabled;
  final bool isReadOnly;
  final int maxLines;
  final int? maxLength;
  final void Function()? onTap;
  final void Function(String)? onChanged;
  final Future<String?> Function(String)? asyncValidator;

  Widget? _buildSuffixIcon(AppSemanticColors semantic) {
    if (isChecking == true) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: semantic.success,
          ),
        ),
      );
    }

    if (isValid == true) {
      return Icon(
        Icons.check_circle_rounded,
        color: semantic.success,
        size: 20,
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final enabledBorderColor = isValid == true
        ? semantic.success
        : semantic.border;

    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      autofocus: autoFocus ?? false,
      validator: validator,
      inputFormatters: inputFormatter,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      autofillHints: autofillHints,
      onTap: onTap,
      onChanged: onChanged,
      enabled: isEnabled ?? true,
      readOnly: isReadOnly,
      maxLines: obscureText ? 1 : maxLines,
      maxLength: maxLength,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: AppTextStyles.bodyMedium(
        context,
      ).copyWith(fontWeight: FontWeight.w400),
      onFieldSubmitted: (value) {
        onFieldSubmitted?.call(value);
        asyncValidator?.call(value);
      },
      onTapOutside: (_) {
        final currentText = controller?.text ?? initialValue ?? '';
        if (currentText.isNotEmpty) {
          asyncValidator?.call(currentText);
        }
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        filled: true,
        fillColor: colorScheme.surface,
        labelStyle: AppTextStyles.bodyRegular(context),
        hintStyle: AppTextStyles.caption(context),
        errorStyle: AppTextStyles.caption(
          context,
        ).copyWith(color: semantic.error),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: colorScheme.onSurfaceVariant)
            : null,
        suffixIcon: _buildSuffixIcon(semantic),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: semantic.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: enabledBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: semantic.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: semantic.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
