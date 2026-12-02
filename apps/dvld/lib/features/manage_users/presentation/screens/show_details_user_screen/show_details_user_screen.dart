import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/manage_users/presentation/screens/shared_user_widgets/user_information_card_widget/user_information_card_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class ShowDetailsUserScreen extends StatelessWidget {
  const ShowDetailsUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Scaffold(
      appBar: AppBar(
        title: Text('User Details', style: AppTextStyles.titleLarge(context)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              const UserInformationCardWidget(),
              verticalSpace(20),
              AppButton.custom(
                label: 'Close',
                icon: Icon(Icons.close, color: semantic.error, size: 22),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  }
                },
              ),
              verticalSpace(12),
            ],
          ),
        ),
      ),
    );
  }
}
