import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserIDTextForm extends StatelessWidget {
  const UserIDTextForm({super.key, required this.controller});

  final TextEditingController? controller;

  static const double _fieldWidth = 250;

  void _syncControllerText(int? userId) {
    final activeController = controller;
    if (activeController == null) return;

    final nextText = userId?.toString() ?? '';
    if (activeController.text != nextText) {
      activeController.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
      buildWhen: (previous, current) =>
          previous.userId != current.userId ||
          previous.screenStatusMode != current.screenStatusMode,
      builder: (context, state) {
        _syncControllerText(state.userId);

        return SizedBox(
          width: _fieldWidth,
          child: AppTextField(
            label: 'User ID',
            controller: controller,
            isReadOnly: true,
            prefixIcon: Icons.badge_outlined,
            hintText: state.isEditMode ? 'User ID' : 'Auto Generated ID',
          ),
        );
      },
    );
  }
}
