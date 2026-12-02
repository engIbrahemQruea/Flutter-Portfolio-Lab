import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/person_selector.dart';
import 'package:material_ui/material_ui.dart';

class FindPersonScreen extends StatelessWidget {
  const FindPersonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Find  Person Screen ',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: PersonSelector(),
    );
  }
}
