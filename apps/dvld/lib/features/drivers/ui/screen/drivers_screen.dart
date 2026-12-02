import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/drivers/ui/screen/widgets/drivers_table.dart';
import 'package:material_ui/material_ui.dart';

class DriversScreen extends StatelessWidget {
  const DriversScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Drivers', style: AppTextStyles.titleLarge(context)),
        centerTitle: true,
      ),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: DriversTable(),
        ),
      ),
    );
  }
}
