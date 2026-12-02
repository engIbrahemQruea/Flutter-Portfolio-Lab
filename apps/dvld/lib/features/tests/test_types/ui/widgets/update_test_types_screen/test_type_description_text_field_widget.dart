// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/inputs/test_type_description_input.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestTypeDescriptionTextFieldWidget extends StatelessWidget {
  const TestTypeDescriptionTextFieldWidget({
    super.key,
    required this.testTypeDescriptionController,
  });

  final TextEditingController testTypeDescriptionController;

  static const double _maxFieldWidth = 350;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UpdateTestTypesScreenCubit>();

    return BlocBuilder<
      UpdateTestTypesScreenCubit,
      UpdateTestTypesScreenCubitState
    >(
      buildWhen: (previous, current) =>
          previous.testTypeDescription != current.testTypeDescription,
      builder: (context, state) {
        final descriptionInput = state.testTypeDescription;

        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: AppTextField(
            controller: testTypeDescriptionController,
            label: 'Test Type Description',
            hintText: 'Enter Test Type Description Here...',
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.next,
            maxLines: 6,
            autoFocus: false,
            prefixIcon: Icons.description_outlined,
            isValid: descriptionInput.isValid,
            validator: (_) => descriptionInput.displayError?.message,
            onChanged: (value) =>
                cubit.onChangeTestTypeDescription(testTypeDescription: value),
          ),
        );
      },
    );
  }
}
