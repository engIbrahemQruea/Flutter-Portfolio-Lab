import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/forms/forms.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/presentation/logic/user_information_card_cubit/user_information_card_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/shared_user_widgets/user_information_card_widget/widgets/login_information_user_widget.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/person_information_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class UserInformationCardWidget extends StatefulWidget {
  const UserInformationCardWidget({super.key, this.onUserSelected});

  final ValueChanged<UserEntity?>? onUserSelected;

  @override
  State<UserInformationCardWidget> createState() =>
      _UserInformationCardWidgetState();
}

class _UserInformationCardWidgetState extends State<UserInformationCardWidget> {
  bool _isLoadingDialogOpen = false;

  void _showLoadingIfNeeded() {
    if (_isLoadingDialogOpen) return;
    _isLoadingDialogOpen = true;
    AppDialogs.showLoading(context: context);
  }

  void _dismissLoadingIfNeeded() {
    if (!_isLoadingDialogOpen) return;
    _isLoadingDialogOpen = false;
    if (mounted) {
      AppDialogs.dismiss(context);
    }
  }

  Future<void> _handleEditPerson(int personId) async {
    final result = await context.pushNamed<bool>(
      DRoutes.addUpdatePeopleScreen,
      queryParameters: {'personId': personId.toString()},
    );

    if (result == true && mounted) {
      await context.read<UserInformationCardCubit>().refreshPersonInfo(
        personID: personId,
      );
    }
  }

  @override
  void dispose() {
    _dismissLoadingIfNeeded();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      UserInformationCardCubit,
      UserInformationCardCubitState
    >(
      listenWhen: (previous, current) =>
          previous.userInformationCardStatus !=
              current.userInformationCardStatus ||
          previous.userEntity != current.userEntity ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        widget.onUserSelected?.call(state.userEntity);

        switch (state.userInformationCardStatus) {
          case RequestStatus.loading:
            _showLoadingIfNeeded();
          case RequestStatus.success:
            _dismissLoadingIfNeeded();
          case RequestStatus.failure:
            _dismissLoadingIfNeeded();
            AppDialogs.showFailure(
              context: context,
              title: 'Error Loading User',
              buttonText: 'OK',
              message: state.errorMessage ?? 'Something went wrong',
            );
          case RequestStatus.initial:
            _dismissLoadingIfNeeded();
        }
      },
      buildWhen: (previous, current) =>
          previous.userInformationCardStatus !=
              current.userInformationCardStatus ||
          previous.peopleEntity != current.peopleEntity ||
          previous.countryName != current.countryName,
      builder: (context, state) {
        return switch (state.userInformationCardStatus) {
          RequestStatus.success => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              verticalSpace(5),
              PersonInformationCard(
                person: state.peopleEntity,
                countryName: state.countryName,
                onEdit: state.peopleEntity?.personId == null
                    ? null
                    : (personId) => _handleEditPerson(personId),
              ),
              verticalSpace(20),
              const LoginInformationUserWidget(),
            ],
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}
