import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/save_close_button_local_d_l_app_widget.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/tab_bar_and_tab_bar_view_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddUpdateLocalDrivingLicenseApplicationScreen extends StatelessWidget {
  const AddUpdateLocalDrivingLicenseApplicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AddUpdateLocalDLAppTitleAppBar(),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(child: TabBarAndTabBarViewWidget()),
            verticalSpace(10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SaveCloseButtonLocalDLAppWidget(),
            ),
            verticalSpace(10),
          ],
        ),
      ),
    );
  }
}

class AddUpdateLocalDLAppTitleAppBar extends StatelessWidget {
  const AddUpdateLocalDLAppTitleAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isEditMode = context.select(
      (AddUpdateLocalDrLiApplicationScreenCubit cubit) =>
          cubit.state.isEditMode,
    );

    return Text(
      isEditMode
          ? 'Update Local Driving License Application'
          : 'Add Local Driving License Application',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.titleLarge(context),
    );
  }
}
