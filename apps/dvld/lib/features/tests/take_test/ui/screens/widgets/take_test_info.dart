import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/tests/take_test/ui/logic/take_test_cubit/take_test_cubit.dart';
import 'package:dvld/features/tests/take_test/ui/screens/widgets/bloc_builder_result_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TakeTestInfo extends StatefulWidget {
  const TakeTestInfo({super.key});

  @override
  State<TakeTestInfo> createState() => _TakeTestInfoState();
}

class _TakeTestInfoState extends State<TakeTestInfo> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final initialNotes = context.read<TakeTestCubit>().state.notes ?? '';
    _notesController = TextEditingController(text: initialNotes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _syncNotesIfExternalChange(String? stateNotes) {
    final targetText = stateNotes ?? '';
    if (_notesController.text == targetText) return;

    _notesController.value = TextEditingValue(
      text: targetText,
      selection: TextSelection.collapsed(offset: targetText.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TakeTestCubit>();

    return BlocListener<TakeTestCubit, TakeTestCubitState>(
      listenWhen: (previous, current) => previous.notes != current.notes,
      listener: (context, state) => _syncNotesIfExternalChange(state.notes),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const BlocBuilderResultRowWidget(),
          AppTextField(
            label: 'Notes',
            hintText: 'Enter notes here...',
            maxLines: 2,
            maxLength: 200,
            controller: _notesController,
            onChanged: cubit.onChangeNotes,
          ),
        ],
      ),
    );
  }
}
