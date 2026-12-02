import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/widgets/validatoin_fine_fees_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class FineFeesField extends StatelessWidget {
  const FineFeesField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.isEnabled = true,
    this.width = 200,
    this.textInputAction = TextInputAction.done,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isEnabled;
  final double? width;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final field = AppTextField(
      label: 'Fine Fees',
      hintText: 'Enter fine fees',
      controller: controller,
      focusNode: focusNode,
      isEnabled: isEnabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      inputFormatter: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
      ],
      validator: ValidationFineFeesField.validate,
      prefixIcon: Icons.payments_outlined,
    );

    if (width == null) return field;

    return SizedBox(
      width: width,
      child: field,
    );
  }
}