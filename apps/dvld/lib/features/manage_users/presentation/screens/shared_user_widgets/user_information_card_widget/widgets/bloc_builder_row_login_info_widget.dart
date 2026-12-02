import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/logic/user_information_card_cubit/user_information_card_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocBuilderRowLoginInfoWidget extends StatelessWidget {
  const BlocBuilderRowLoginInfoWidget({super.key});

  String _formatActiveStatus(bool? isActive) => switch (isActive) {
    true => 'Active',
    false => 'Inactive',
    null => '???',
  };

  Color _activeStatusColor(
    bool? isActive,
    AppSemanticColors semantic,
    BuildContext context,
  ) => switch (isActive) {
    true => semantic.success,
    false => semantic.error,
    null => AppTextStyles.bodyRegular(context).color ?? Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocBuilder<UserInformationCardCubit, UserInformationCardCubitState>(
      buildWhen: (previous, current) =>
          previous.userEntity != current.userEntity,
      builder: (context, state) {
        final user = state.userEntity;
        final userIdText = user?.userID?.toString() ?? '???';
        final userNameText = user?.userName ?? '???';
        final activeText = _formatActiveStatus(user?.isActive);
        final activeColor = _activeStatusColor(
          user?.isActive,
          semantic,
          context,
        );

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'User ID : $userIdText',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            horizontalSpace(24),
            Flexible(
              child: Text(
                'User Name : $userNameText',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyRegular(context),
              ),
            ),
            horizontalSpace(24),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'is Active : ',
                    style: AppTextStyles.bodyRegular(context),
                  ),
                  Text(
                    activeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: activeColor, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
