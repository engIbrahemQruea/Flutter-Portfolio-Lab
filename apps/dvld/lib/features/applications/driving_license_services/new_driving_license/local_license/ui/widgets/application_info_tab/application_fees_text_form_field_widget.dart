import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

class ApplicationFeesTextFieldWidget extends StatelessWidget {
  const ApplicationFeesTextFieldWidget({
    super.key,
    required this.appFeesController,
  });

  final TextEditingController appFeesController;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Application Fees',
      hintText: 'N/A',
      prefixIcon: Icons.payments_outlined,
      isReadOnly: true,
      controller: appFeesController,
    );
  }
}
