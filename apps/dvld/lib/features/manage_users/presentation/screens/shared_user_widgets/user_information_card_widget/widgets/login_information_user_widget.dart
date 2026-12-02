import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/screens/shared_user_widgets/user_information_card_widget/widgets/bloc_builder_row_login_info_widget.dart';
import 'package:material_ui/material_ui.dart';

class LoginInformationUserWidget extends StatelessWidget {
  const LoginInformationUserWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Card.outlined(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: semantic.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Login Information', style: AppTextStyles.titleLarge(context)),
            verticalSpace(10),
            const BlocBuilderRowLoginInfoWidget(),
          ],
        ),
      ),
    );
  }
}
