import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/people/presentation/person_details_screen/logic/person_details_cubit/person_details_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/person_information_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.personId});

  final int personId;

  Future<void> _handleEditPerson(
    BuildContext context,
    int targetPersonId,
  ) async {
    final result = await context.pushNamed<bool>(
      DRoutes.addUpdatePeopleScreen,
      queryParameters: {'personId': targetPersonId.toString()},
    );

    if (result == true && context.mounted) {
      await context.read<PersonDetailsCubit>().getInfoPersonDetailsById(
        personID: targetPersonId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Person Details', style: AppTextStyles.titleLarge(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              verticalSpace(20),
              BlocBuilder<PersonDetailsCubit, PersonDetailsState>(
                builder: (context, state) {
                  return switch (state) {
                    PersonDetailsLoading() => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    PersonDetailsSuccess(:final peopleEntity) =>
                      PersonInformationCard(
                        person: peopleEntity,
                        countryName: context
                            .read<PersonDetailsCubit>()
                            .countryName,
                        onEdit: peopleEntity?.personId == null
                            ? null
                            : (id) => _handleEditPerson(context, id),
                      ),
                    PersonDetailsFailure(:final errorMessage) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: semantic.error),
                        ),
                      ),
                    ),
                    _ => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'Something went wrong',
                          style: AppTextStyles.bodyRegular(context),
                        ),
                      ),
                    ),
                  };
                },
              ),
              verticalSpace(20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 12,
                children: [
                  AppButton.icon(
                    label: 'Close',
                    icon: Icon(Icons.close, color: semantic.error, size: 22),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      }
                    },
                  ),
                  AppButton.icon(
                    label: 'Close && Refresh',
                    icon: Icon(
                      Icons.refresh,
                      color: colorScheme.surface,
                      size: 22,
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop(true);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
