import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NextButtonWidget extends StatelessWidget {
  const NextButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final appCubit = context.read<AddUpdateLocalDrLiApplicationScreenCubit>();

    final canProceed = context.select(
      (AddUpdateLocalDrLiApplicationScreenCubit cubit) =>
          cubit.state.hasPersonSelectedId &&
          !cubit.state.loadLocalDrLiAppInfoStatus.isLoading,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: AppButton.custom(
        label: 'Next',
        icon: Icon(
          Icons.arrow_circle_right,
          size: 24,
          color: colorScheme.onPrimary,
        ),
        onPressed: canProceed ? appCubit.onPressNextButton : null,
      ),
    );
  }
}
