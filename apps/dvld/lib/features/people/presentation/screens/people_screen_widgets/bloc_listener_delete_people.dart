import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/presentation/logic/cubit/get_all_people_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BlocListenerDeletePeople extends StatefulWidget {
  const BlocListenerDeletePeople({super.key, this.onDeleted});

  final VoidCallback? onDeleted;

  @override
  State<BlocListenerDeletePeople> createState() =>
      _BlocListenerDeletePeopleState();
}

class _BlocListenerDeletePeopleState extends State<BlocListenerDeletePeople> {
  bool _isLoadingDialogOpen = false;

  void _dismissLoadingDialog() {
    if (_isLoadingDialogOpen && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _isLoadingDialogOpen = false;
    }
  }

  void _showLoadingDialog() {
    if (_isLoadingDialogOpen) return;
    _isLoadingDialogOpen = true;

    final colorScheme = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: CircularProgressIndicator(color: colorScheme.primary),
        ),
      ),
    );
  }

  void _showResultDialog({
    required bool isSuccess,
    required String title,
    required String message,
    VoidCallback? onConfirm,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final accentColor = isSuccess ? semantic.success : semantic.error;
    final iconData = isSuccess
        ? Icons.check_circle_outline_rounded
        : Icons.error_outline_rounded;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: semantic.border),
          ),
          icon: Icon(iconData, size: 36, color: accentColor),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMedium(
              context,
            ).copyWith(color: accentColor, fontWeight: FontWeight.w700),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyRegular(context),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onConfirm?.call();
              },
              child: Text('OK', style: AppTextStyles.button(context)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _dismissLoadingDialog();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GetAllPeopleCubit, GetAllPeopleState>(
      listener: (context, state) {
        switch (state) {
          case DeletePeopleLoading():
            _showLoadingDialog();
          case DeletePeopleSuccess():
            _dismissLoadingDialog();
            _showResultDialog(
              isSuccess: true,
              title: 'Success',
              message: 'Person deleted successfully',
              onConfirm: () {
                widget.onDeleted?.call();
                if (context.canPop()) {
                  context.pop(true);
                }
              },
            );
          case DeletePeopleFailure(:final errMessage):
            _dismissLoadingDialog();
            _showResultDialog(
              isSuccess: false,
              title: 'Error',
              message: errMessage,
            );
          default:
            break;
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
