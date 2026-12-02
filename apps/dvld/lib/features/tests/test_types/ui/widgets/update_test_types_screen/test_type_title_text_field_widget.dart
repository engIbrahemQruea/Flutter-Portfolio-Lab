// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/inputs/inputs.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestTypeTitleTextFieldWidget extends StatelessWidget {
  const TestTypeTitleTextFieldWidget({
    super.key,
    required this.testTypeTitleController,
  });

  final TextEditingController testTypeTitleController;

  static const double _maxFieldWidth = 350;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UpdateTestTypesScreenCubit>();

    return BlocBuilder<
      UpdateTestTypesScreenCubit,
      UpdateTestTypesScreenCubitState
    >(
      buildWhen: (previous, current) =>
          previous.testTypeTitle != current.testTypeTitle,
      builder: (context, state) {
        final titleInput = state.testTypeTitle;

        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: AppTextField(
            controller: testTypeTitleController,
            label: 'Test Type Title',
            hintText: 'Enter Test Type Title Here...',
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            autoFocus: true,
            prefixIcon: Icons.apps_outlined,
            isValid: titleInput.isValid,
            validator: (_) => titleInput.displayError?.message,
            onChanged: (value) =>
                cubit.onChangeTestTypeTitle(testTypeTitle: value),
          ),
        );
      },
    );
  }
}
