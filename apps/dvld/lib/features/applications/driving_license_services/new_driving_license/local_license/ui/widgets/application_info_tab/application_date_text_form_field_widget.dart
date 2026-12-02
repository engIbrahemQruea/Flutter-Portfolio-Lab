import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

class ApplicationDateTextFieldWidget extends StatelessWidget {
  const ApplicationDateTextFieldWidget({
    super.key,
    required this.appDateController,
  });

  final TextEditingController appDateController;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Application Date',
      hintText: 'N/A',
      prefixIcon: Icons.date_range_outlined,
      isReadOnly: true,
      controller: appDateController,
    );
  }
}
