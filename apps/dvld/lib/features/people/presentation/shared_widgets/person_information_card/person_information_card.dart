import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/helepers/type_def.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/widgets/person_field_grid.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/widgets/person_header_info.dart';
import 'package:material_ui/material_ui.dart';

class PersonInformationCard extends StatelessWidget {
  const PersonInformationCard({
    super.key,
    this.person,
    this.onEdit,
    this.countryName,
  });

  final PeopleEntity? person;
  final PersonIdCallback? onEdit;
  final String? countryName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person_pin_outlined,
                  size: 22,
                  color: colorScheme.primary,
                ),
                horizontalSpace(8),
                Text(
                  'Person Information',
                  style: AppTextStyles.titleLarge(
                    context,
                  ).copyWith(fontSize: 19),
                ),
              ],
            ),
            Divider(
              height: 18,
              thickness: 0.8,
              color: colorScheme.outlineVariant,
            ),
            PersonHeaderInfo(person: person, onEdit: onEdit),
            verticalSpace(12),
            PersonFieldGrid(person: person, countryName: countryName),
          ],
        ),
      ),
    );
  }
}
