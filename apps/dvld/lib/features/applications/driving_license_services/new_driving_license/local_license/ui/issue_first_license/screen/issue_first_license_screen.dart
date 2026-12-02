import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/issue_first_license/widgets/bloc_listener_save_close_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/issue_first_license/widgets/card_note_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/driving_license_application_info.dart';
import 'package:material_ui/material_ui.dart';

class IssueFirstLicenseScreen extends StatelessWidget {
  const IssueFirstLicenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Issue First License',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              DrivingLicenseApplicationInfo(),
              CardNoteWidget(),
              BlocListenerSaveCloseWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
