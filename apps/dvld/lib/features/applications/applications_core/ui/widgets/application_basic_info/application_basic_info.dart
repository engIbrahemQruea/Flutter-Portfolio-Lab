import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/info_card_widget.dart';
import 'package:dvld/core/widgets/info_link_button.dart';
import 'package:dvld/core/widgets/info_tile.dart';
import 'package:dvld/features/applications/application_types/domain/entity/application_type_entity.dart';
import 'package:dvld/features/applications/applications_core/application_helper/extention_application_status.dart';
import 'package:dvld/features/applications/applications_core/domain/entities/application_entity.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:material_ui/material_ui.dart';

class ApplicationBasicInfo extends StatelessWidget {
  const ApplicationBasicInfo({
    super.key,
    required this.application,
    required this.person,
    required this.applicationType,
    required this.createdByUser,
  });

  final ApplicationEntity? application;
  final PeopleEntity? person;
  final ApplicationTypeEntity? applicationType;
  final UserEntity? createdByUser;

  static const String _missingText = 'N/A';
  static const String _missingDate = '??/??/????';

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final int? personId = person?.personId;
    final String applicationIdText =
        application?.applicationId?.toString() ?? _missingText;
    final String statusText =
        application?.applicationStatus.englishName ?? _missingText;
    final String applicantText = person?.fullName ?? _missingText;
    final String typeText =
        applicationType?.applicationTypeTitle ?? _missingText;
    final String dateText =
        application?.applicationDate.toFormattedDate ?? _missingDate;
    final String statusDateText =
        application?.lastStatusDate.toFormattedDate ?? _missingDate;
    final String createdByText = createdByUser?.userName ?? _missingText;
    final String feesText = application?.paidFees?.toString() ?? _missingText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoCardWidget(
          icon: '👤',
          title: 'Application Basic Info',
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
                      InfoTile(label: 'ID', value: applicationIdText),
                      InfoTile(label: 'Status', value: statusText),
                      InfoTile(label: 'Applicant', value: applicantText),
                      InfoTile(label: 'Type', value: typeText),
                      InfoTile(label: 'Date', value: dateText),
                      InfoTile(label: 'Status Date', value: statusDateText),
                      InfoTile(label: 'Created By', value: createdByText),
                      InfoTile(
                        label: 'Fees',
                        value: feesText,
                        valueColor: semantic.success,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              InfoLinkButton(
                label: 'View Person Info',
                onTap: personId != null
                    ? () => context.pushNamed(
                        DRoutes.personDetailsScreen,
                        queryParameters: {'personId': personId.toString()},
                      )
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
