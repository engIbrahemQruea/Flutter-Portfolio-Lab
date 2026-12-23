import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/presentation/logic/cubit/get_all_people_cubit.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/custom_row_filter_widget.dart';
import 'package:dvld/features/people/presentation/screens/people_screen_widgets/people_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Manage People', style: AppTextStyles.titleLarge(context)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isShortHeight = constraints.maxHeight < 550;
          return Column(
            children: [
              const CustomRowFilterWidget(),
              verticalSpace(isShortHeight ? 4 : 10),
              Expanded(
                child: BlocBuilder<GetAllPeopleCubit, GetAllPeopleState>(
                  builder: (context, state) {
                    if (state is GetAllPeopleLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: colorScheme.primary,
                        ),
                      );
                    }

                    if (state is GetAllPeopleSuccess) {
                      final people = state.people
                          .whereType<PeopleEntity>()
                          .toList();

                      if (people.isEmpty) {
                        return Center(
                          child: Text(
                            ' No people found. Please add some people. ',
                            style: AppTextStyles.bodyRegular(context),
                          ),
                        );
                      }

                      return PeopleGridView(people: people);
                    }

                    if (state is GetAllPeopleFailure) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            state.errMessage,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium(
                              context,
                            ).copyWith(color: semantic.error),
                          ),
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
