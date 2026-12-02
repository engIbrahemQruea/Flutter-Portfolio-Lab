import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/test_types/ui/logic/update_test_types_screen_cubit/update_test_types_screen_cubit.dart';
import 'package:dvld/features/tests/test_types/ui/widgets/index_test_types_widgets.dart';
import 'package:dvld/features/tests/test_types/ui/widgets/update_test_types_screen/helper/update_test_types_screen_controllers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UpdateTestTypesScreen extends StatefulWidget {
  const UpdateTestTypesScreen({super.key});

  @override
  State<UpdateTestTypesScreen> createState() => _UpdateTestTypesScreenState();
}

class _UpdateTestTypesScreenState extends State<UpdateTestTypesScreen> {
  late final UpdateTestTypesScreenControllers _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = UpdateTestTypesScreenControllers();
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  void _populateControllers(UpdateTestTypesScreenCubitState state) {
    _controllers.testTypeIdController.text = state.testTypeId?.toString() ?? '';
    _controllers.testTypeTitleController.text = state.testTypeTitle.value;
    _controllers.testTypeDescriptionController.text =
        state.testTypeDescription.value;
    _controllers.testTypeFeeController.text =
        state.testTypeFee.value?.toString() ?? '';
  }

  void _onLoadStateChanged(
    BuildContext context,
    UpdateTestTypesScreenCubitState state,
  ) {
    final status = state.loadTestTypesStatus;

    if (status.isLoading) {
      AppDialogs.showLoading(context: context);
      return;
    }

    if (status.isSuccess) {
      AppDialogs.dismiss(context);
      _populateControllers(state);
      return;
    }

    if (status.isFailure) {
      AppDialogs.dismiss(context);
      AppDialogs.showFailure(
        context: context,
        title: 'Error Loading Test Types',
        message: state.errorMessage,
        buttonText: 'Ok',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Update Test Types',
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(color: colorScheme.onSurface),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            BlocListener<
              UpdateTestTypesScreenCubit,
              UpdateTestTypesScreenCubitState
            >(
              listenWhen: (previous, current) =>
                  previous.loadTestTypesStatus != current.loadTestTypesStatus,
              listener: _onLoadStateChanged,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 20,
                      children: [
                        TestTypeIdTextFieldWidget(
                          appTypeIdController:
                              _controllers.testTypeIdController,
                        ),
                        TestTypeTitleTextFieldWidget(
                          testTypeTitleController:
                              _controllers.testTypeTitleController,
                        ),
                        TestTypeDescriptionTextFieldWidget(
                          testTypeDescriptionController:
                              _controllers.testTypeDescriptionController,
                        ),
                        TestTypeFeeTextFieldWidget(
                          testTypeFeeController:
                              _controllers.testTypeFeeController,
                        ),
                        TestTypeSaveCloseButtonWidget(
                          testTypeController: _controllers,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
