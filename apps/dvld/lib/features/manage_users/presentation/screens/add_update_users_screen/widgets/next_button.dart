import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NextButton extends StatelessWidget {
  const NextButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<AddUpdateUserFormCubit>();

    return BlocListener<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
      listenWhen: (previous, current) =>
          previous.nextButtonStatus != current.nextButtonStatus,
      listener: (context, state) {
        switch (state.nextButtonStatus) {
          case NextButtonStatus.exist:
            AppDialogs.showFailure(
              context: context,
              title: 'Select Another Person',
              buttonText: 'OK',
              message: 'Selected person already has a user account.',
            );
          case NextButtonStatus.personNotSelected:
            AppDialogs.showFailure(
              context: context,
              title: 'Select Person',
              buttonText: 'OK',
              message: 'Please select a person to proceed.',
            );
          case NextButtonStatus.failure:
            AppDialogs.showFailure(
              context: context,
              title: 'Error',
              buttonText: 'OK',
              message: 'Something went wrong',
            );
          default:
            break;
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AppButton.custom(
          icon: Icon(
            Icons.arrow_circle_right,
            size: 24,
            color: colorScheme.surface,
          ),
          label: 'Next',
          onPressed: cubit.onPressNextButton,
        ),
      ),
    );
  }
}
