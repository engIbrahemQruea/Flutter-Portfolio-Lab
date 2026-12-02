import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/driving_license_application_info.dart';
import 'package:material_ui/material_ui.dart';

class ShowLocalDrivingLicenseApplicationInfoScreen extends StatelessWidget {
  const ShowLocalDrivingLicenseApplicationInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Local Driving License Application Info',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const DrivingLicenseApplicationInfo(),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton.icon(
                  label: 'Close',
                  icon: Icon(Icons.close, size: 20, color: semantic.error),
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    if (navigator.canPop()) {
                      navigator.pop();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
