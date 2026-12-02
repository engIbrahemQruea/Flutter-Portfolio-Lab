import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/logic/change_password_user_screen_cubit/cubit/change_password_user_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/change_password_user_screen/widgets/change_password_form_field_widget.dart';
import 'package:dvld/features/manage_users/presentation/screens/change_password_user_screen/widgets/save_close_row_button_widget.dart';
import 'package:dvld/features/manage_users/presentation/screens/shared_user_widgets/user_information_card_widget/user_information_card_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordUserScreen extends StatelessWidget {
  const ChangePasswordUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Change Password',
          style: AppTextStyles.titleLarge(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UserInformationCardWidget(
                onUserSelected: (user) {
                  if (user != null && context.mounted) {
                    context.read<ChangePasswordUserCubit>().onUserSelected(
                      user: user,
                    );
                  }
                },
              ),
              verticalSpace(15),
              const ChangePasswordFormFieldWidget(),
              verticalSpace(20),
              const SaveCloseRowButtonWidget(),
              verticalSpace(12),
            ],
          ),
        ),
      ),
    );
  }
}
