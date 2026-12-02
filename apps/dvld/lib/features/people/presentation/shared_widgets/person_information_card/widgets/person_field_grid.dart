import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:material_ui/material_ui.dart';

class PersonFieldGrid extends StatelessWidget {
  const PersonFieldGrid({super.key, this.person, this.countryName});

  final PeopleEntity? person;
  final String? countryName;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    // In body text, use words instead of comparison symbols when needed.
    final columns = screenWidth > 600 ? 3 : 2;
    final genderText = switch (person?.gender) {
      0 => 'Male',
      1 => 'Female',
      _ => '---',
    };

    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 4,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _PersonFieldTile(
          icon: Icons.numbers,
          label: 'National No',
          value: person?.nationalNo ?? '???',
        ),
        _PersonFieldTile(
          icon: Icons.wc_outlined,
          label: 'Gender',
          value: genderText,
        ),
        _PersonFieldTile(
          icon: Icons.cake_outlined,
          label: 'Date of Birth',
          value: person?.dateOfBirth ?? '???',
        ),
        _PersonFieldTile(
          icon: Icons.phone_outlined,
          label: 'Phone',
          value: person?.phone ?? '---',
        ),
        _PersonFieldTile(
          icon: Icons.email_outlined,
          label: 'Email',
          value: person?.email ?? "Don't Have",
        ),
        _PersonFieldTile(
          icon: Icons.public,
          label: 'Country',
          value: countryName ?? 'N/A',
        ),
        _PersonFieldTile(
          icon: Icons.location_on_outlined,
          label: 'Address',
          value: person?.address ?? '???',
        ),
      ],
    );
  }
}

class _PersonFieldTile extends StatelessWidget {
  const _PersonFieldTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Container(
      decoration: BoxDecoration(
        color: semantic.surfaceAlt,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: semantic.border),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: colorScheme.primary),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 10.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(fontSize: 13.5, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
