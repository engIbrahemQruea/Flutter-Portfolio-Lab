import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AddPersonButton extends StatelessWidget {
  const AddPersonButton({super.key});

  Future<void> _openAddPersonScreen(BuildContext context) async {
    final createdPerson = await context.pushNamed<PeopleEntity>(
      DRoutes.addUpdatePeopleScreen,
    );

    if (createdPerson == null || !context.mounted) return;

    //  context.read<PersonSelectorCubit>().onPersonSelectedManually(createdPerson);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppButton.custom(
      label: 'Add',
      icon: Icon(Icons.add, size: 20, color: colorScheme.onPrimary),
      onPressed: () => _openAddPersonScreen(context),
    );
  }
}
