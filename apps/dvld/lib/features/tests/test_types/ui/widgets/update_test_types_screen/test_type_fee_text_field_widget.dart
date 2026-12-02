// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/inputs/test_type_fees_input.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestTypeFeeTextFieldWidget extends StatelessWidget {
  const TestTypeFeeTextFieldWidget({
    super.key,
    required this.testTypeFeeController,
  });

  final TextEditingController testTypeFeeController;

  static const double _maxFieldWidth = 350;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UpdateTestTypesScreenCubit>();

    return BlocBuilder<
      UpdateTestTypesScreenCubit,
      UpdateTestTypesScreenCubitState
    >(
      buildWhen: (previous, current) =>
          previous.testTypeFee != current.testTypeFee,
      builder: (context, state) {
        final testTypeFee = state.testTypeFee;

        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: AppTextField(
            controller: testTypeFeeController,
            label: 'Test Type Fee',
            hintText: 'Enter Test Type Fee Here...',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.price_change_outlined,
            isValid: testTypeFee.isValid,
            validator: (_) => testTypeFee.displayError?.message,
            onChanged: (value) => cubit.onChangeTestTypeFee(testTypeFee: value),
          ),
        );
      },
    );
  }
}
