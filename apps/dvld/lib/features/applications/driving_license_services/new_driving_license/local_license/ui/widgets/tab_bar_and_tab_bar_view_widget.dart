import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/helepers/add_update_local_driving_license_application_screen_controllers.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/application_info_tab_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/person_info_tab_widget.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TabBarAndTabBarViewWidget extends StatefulWidget {
  const TabBarAndTabBarViewWidget({super.key});

  @override
  State<TabBarAndTabBarViewWidget> createState() =>
      _TabBarAndTabBarViewWidgetState();
}

class _TabBarAndTabBarViewWidgetState extends State<TabBarAndTabBarViewWidget>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  late final AddUpdateLocalDrivingLicenseApplicationScreenControllers
  _controllers;

  static const String _missingValue = 'N/A';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _controllers = AddUpdateLocalDrivingLicenseApplicationScreenControllers();

    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging && mounted) {
      context.read<AddUpdateLocalDrLiApplicationScreenCubit>().onChangeTabIndex(
        valueIndex: _tabController.index,
      );
    }
  }

  void _initControllers(AddUpdateLocalDrLiApplicationScreenCubitState state) {
    final int? appId = state.localDriLiceApplicationId;
    final String? userName = state.isAddMode
        ? state.createdByUser?.userName
        : state.userEntity?.userName;

    _controllers.dLApplicationIdController.text = appId != null
        ? appId.toString()
        : _missingValue;
    _controllers.createdByUserIdController.text =
        (userName != null && userName.isNotEmpty) ? userName : _missingValue;
    _controllers.applicationDateController.text =
        state.applicationDate.toFormattedDate;
    _controllers.applicationFeesController.text = state.applicationFee
        .toString();
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final personSelectorCubit = context.read<PersonSelectorCubit>();

    return BlocConsumer<
      AddUpdateLocalDrLiApplicationScreenCubit,
      AddUpdateLocalDrLiApplicationScreenCubitState
    >(
      listenWhen: (previous, current) =>
          previous.selectedTabIndex != current.selectedTabIndex ||
          previous.loadLocalDrLiAppInfoStatus !=
              current.loadLocalDrLiAppInfoStatus ||
          previous.saveButtonStatus.saveStatus !=
              current.saveButtonStatus.saveStatus,
      buildWhen: (previous, current) =>
          previous.loadLocalDrLiAppInfoStatus !=
          current.loadLocalDrLiAppInfoStatus,
      listener: (context, state) {
        if (_tabController.index != state.selectedTabIndex) {
          _tabController.animateTo(state.selectedTabIndex);
        }

        if (state.loadLocalDrLiAppInfoStatus.isSuccess ||
            state.saveButtonStatus.saveStatus.isSuccess) {
          _initControllers(state);
        }

        if (state.loadLocalDrLiAppInfoStatus.isSuccess) {
          personSelectorCubit.loadInfoPersonByPersonID(
            personID: state.personSelectedId,
          );
        }
      },
      builder: (context, state) {
        if (state.loadLocalDrLiAppInfoStatus.isLoading) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          );
        }

        if (state.loadLocalDrLiAppInfoStatus.isFailure) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                state.errorMessage ?? 'Failed to load application details.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: colorScheme.error),
              ),
            ),
          );
        }

        final tabLabelStyle = AppTextStyles.titleSmall(
          context,
        ).copyWith(fontWeight: FontWeight.w600);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: TabBar(
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                indicatorColor: colorScheme.primary,
                labelStyle: tabLabelStyle,
                unselectedLabelStyle: tabLabelStyle,
                mouseCursor: WidgetStateMouseCursor.clickable,
                tabs: const [
                  Tab(text: 'Person Information'),
                  Tab(text: 'Application Information'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  const PersonInfoTabWidget(),
                  ApplicationInfoTabWidget(controllers: _controllers),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
