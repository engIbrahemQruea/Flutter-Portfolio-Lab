import 'package:dvld/core/helpers/forms/enums.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/helpers/add_update_user_screen_controllers.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/login_info_tab.dart';
import 'package:dvld/features/manage_users/presentation/screens/add_update_users_screen/widgets/person_info_tab.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TabBarAndTabBarView extends StatefulWidget {
  const TabBarAndTabBarView({super.key});

  @override
  State<TabBarAndTabBarView> createState() => _TabBarAndTabBarViewState();
}

class _TabBarAndTabBarViewState extends State<TabBarAndTabBarView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final AddUpdateUserScreenControllers _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = AddUpdateUserScreenControllers();
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging && mounted) {
        context.read<AddUpdateUserFormCubit>().onChangeTabIndex(
          _tabController.index,
        );
      }
    });
  }

  void _syncControllersFromState(AddUpdateUserFormCubitState state) {
    _controllers.userIdController.text = state.userId?.toString() ?? '';
    _controllers.userNameController.text = state.userName.value ?? '';
    _controllers.passwordController.text = state.password.value ?? '';
    _controllers.confirmPasswordController.text =
        state.confirmPassword.value ?? '';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocListener<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
      listenWhen: (previous, current) =>
          previous.selectedTabIndex != current.selectedTabIndex ||
          (previous.loadUserStatus != current.loadUserStatus &&
              current.loadUserStatus == RequestStatus.success) ||
          (previous.saveButtonStatus != current.saveButtonStatus &&
              current.saveButtonStatus.isSuccess),
      listener: (context, state) {
        if (_tabController.index != state.selectedTabIndex &&
            !_tabController.indexIsChanging) {
          _tabController.animateTo(state.selectedTabIndex);
        }

        if (state.loadUserStatus == RequestStatus.success) {
          _syncControllersFromState(state);
          if (state.personId != null) {
            context.read<PersonSelectorCubit>().loadInfoPersonByPersonID(
              personID: state.personId!,
            );
          }
        } else if (state.saveButtonStatus.isSuccess) {
          _controllers.userIdController.text = state.userId?.toString() ?? '';
        }
      },
      child: BlocBuilder<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
        buildWhen: (previous, current) =>
            previous.loadUserStatus != current.loadUserStatus,
        builder: (context, state) {
          return switch (state.loadUserStatus) {
            RequestStatus.loading => Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
            RequestStatus.failure => Center(
              child: Text(
                'Failed to load user data',
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: semantic.error),
              ),
            ),
            _ => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: colorScheme.primary,
                    unselectedLabelColor: colorScheme.onSurfaceVariant,
                    indicatorColor: colorScheme.primary,
                    labelStyle: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.w700),
                    unselectedLabelStyle: AppTextStyles.bodyRegular(context),
                    mouseCursor: WidgetStateMouseCursor.clickable,
                    tabs: const [
                      Tab(text: 'Person Information'),
                      Tab(text: 'Login Information'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      const PersonInfoTab(),
                      LoginInfoTab(controllers: _controllers),
                    ],
                  ),
                ),
              ],
            ),
          };
        },
      ),
    );
  }
}
