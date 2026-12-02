import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/widgets/info_card_widget.dart';
import 'package:dvld/core/widgets/info_link_button.dart';
import 'package:dvld/core/widgets/info_tile.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/license_class_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/domain/entities/local_driving_license_application_entity.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/widgets/tests_progress_bar.dart';
import 'package:material_ui/material_ui.dart';

class DrivingLicenseApplicationInfoSection extends StatelessWidget {
  const DrivingLicenseApplicationInfoSection({
    super.key,
    required this.localDrLiAppEntity,
    required this.licenseClassEntity,
    required this.passedTestCount,
  });

  final LocalDrivingLicenseApplicationEntity? localDrLiAppEntity;
  final LicenseClassEntity? licenseClassEntity;
  final int passedTestCount;

  static const String _missingValue = 'N/A';
  static const int _totalRequiredTests = 3;

  @override
  Widget build(BuildContext context) {
    final int? localAppId = localDrLiAppEntity?.localDrLiAppId;
    final String appIdText = localAppId?.toString() ?? _missingValue;
    final String classNameText = licenseClassEntity?.className ?? _missingValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoCardWidget(
          icon: '📝',
          title: 'Driving License Application Info',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isNarrow = constraints.maxWidth < 480;
                  final int crossAxisCount = isNarrow ? 1 : 2;
                  final double aspectRatio = isNarrow ? 6.5 : 5.2;

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: aspectRatio,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: [
                      InfoTile(label: 'D.L.App ID', value: appIdText),
                      InfoTile(
                        label: 'Applied For License',
                        value: classNameText,
                      ),
                    ],
                  );
                },
              ),
              verticalSpace(14),
              TestsProgressBar(
                passed: passedTestCount,
                total: _totalRequiredTests,
              ),
              verticalSpace(12),
              InfoLinkButton(
                label: 'Show License Info',
                onTap: () => context.pushNamed(
                  DRoutes.showLicenseInfoScreen,
                  queryParameters: {
                    'localDrLiApplicationId': localAppId.toString(),
                    'licenseId': '0',
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
