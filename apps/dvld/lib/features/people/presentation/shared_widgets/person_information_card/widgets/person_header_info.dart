import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/person_avatar.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/helepers/type_def.dart';
import 'package:material_ui/material_ui.dart';

class PersonHeaderInfo extends StatelessWidget {
  const PersonHeaderInfo({super.key, required this.person, this.onEdit});

  final PeopleEntity? person;
  final PersonIdCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentPerson = person;
    final personId = currentPerson?.personId;

    return Row(
      children: [
        PersonAvatar(imagePath: currentPerson?.imagePath, size: 104),
        horizontalSpace(14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentPerson?.fullName ?? '???',
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              verticalSpace(4),
              Text(
                'National No : ${currentPerson?.nationalNo ?? '---'} · #${personId ?? '---'}',
                style: AppTextStyles.caption(context).copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (onEdit != null && personId != null)
          TextButton.icon(
            onPressed: () => onEdit?.call(personId),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(
              'Edit Info',
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
