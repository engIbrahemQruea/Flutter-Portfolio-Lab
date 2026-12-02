// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/screens/sub_screens/widgets_add_update_people_screen/body_add_update_screen.dart';
import 'package:material_ui/material_ui.dart';

class AddUpdatePeopleScreen extends StatelessWidget {
  const AddUpdatePeopleScreen({super.key, this.personId});

  final int? personId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          personId == null ? 'Add People Screen' : 'Update People Screen',
          style: AppTextStyles.titleLarge(context),
        ),
      ),
      body: BodyAddUpdateScreen(personId: personId),
    );
  }
}
