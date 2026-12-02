import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/licenses/licenses_core/ui/license_history_screen/ui/screens/widgets/person_license_history_content.dart';
import 'package:material_ui/material_ui.dart';

class PersonLicenseHistoryScreen extends StatelessWidget {
  const PersonLicenseHistoryScreen({super.key, this.personId});

  final int? personId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'License History',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: PersonLicenseHistoryContent(personID: personId),
        ),
      ),
    );
  }
}
