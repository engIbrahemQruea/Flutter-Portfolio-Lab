// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:dvld/features/tests/test_types/ui/widgets/update_test_types_screen/helper/update_test_types_screen_controllers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestTypeSaveCloseButtonWidget extends StatelessWidget {
  const TestTypeSaveCloseButtonWidget({
    super.key,
    required this.testTypeController,
  });

  final UpdateTestTypesScreenControllers testTypeController;

  void _onSaveStatusChanged(
    BuildContext context,
    UpdateTestTypesScreenCubitState state,
  ) {
    final saveStatus = state.saveButtonStatusTestTypes;

    if (saveStatus.isLoading) {
      AppDialogs.showLoading(context: context);
      return;
    }

    if (saveStatus.isSuccess || saveStatus.isFailure) {
      AppDialogs.dismiss(context);
    }

    if (saveStatus.isSuccess) {
      AppDialogs.showSuccess(
        context: context,
        title: 'Success',
        buttonText: 'Ok',
        message: 'Updated Test Type Successfully',
      );
    } else if (saveStatus.isFailure) {
      AppDialogs.showFailure(
        context: context,
        title: 'Error Saving Test Type',
        message: saveStatus.errorMessage ?? 'Something went wrong',
        buttonText: 'Ok',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final cubit = context.read<UpdateTestTypesScreenCubit>();

    return BlocListener<
      UpdateTestTypesScreenCubit,
      UpdateTestTypesScreenCubitState
    >(
      listenWhen: (previous, current) =>
          previous.saveButtonStatusTestTypes !=
          current.saveButtonStatusTestTypes,
      listener: _onSaveStatusChanged,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        runSpacing: 12,
        children: [
          AppButton.custom(
            label: 'Close',
            icon: Icon(Icons.close, size: 20, color: semantic.error),
            onPressed: () => context.pop(),
          ),
          BlocSelector<
            UpdateTestTypesScreenCubit,
            UpdateTestTypesScreenCubitState,
            bool
          >(
            selector: (state) => state.saveButtonStatusTestTypes.isLoading,
            builder: (context, isLoading) {
              return AppButton.custom(
                label: 'Save',
                icon: Icon(Icons.save, size: 20, color: semantic.success),
                loading: isLoading,
                onPressed: isLoading ? null : cubit.saveButtonTestType,
              );
            },
          ),
        ],
      ),
    );
  }
}
