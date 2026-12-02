import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PersonSelectorCubit>();

    return BlocListener<PersonSelectorCubit, PersonSelectorCubitState>(
      listenWhen: (previous, current) =>
          previous.searchStatus != current.searchStatus,
      listener: (context, state) {
        if (state.searchStatus == EnRequestStatus.failure) {
          AppDialogs.showFailure(
            context: context,
            title: 'Search Error',
            buttonText: 'OK',
            message: state.errorMessage ?? 'Unable to find person.',
          );
        }
      },
      child: BlocBuilder<PersonSelectorCubit, PersonSelectorCubitState>(
        buildWhen: (previous, current) =>
            previous.filterInputValue != current.filterInputValue ||
            previous.searchStatus != current.searchStatus,
        builder: (context, state) {
          final hasInput = state.filterInputValue?.trim().isNotEmpty ?? false;
          final isLoading = state.searchStatus == EnRequestStatus.loading;
          final canSearch = hasInput && !isLoading;

          return AppButton.custom(
            label: 'Search',
            icon: const Icon(Icons.search),
            onPressed: canSearch ? cubit.onPressedSearchButton : null,
          );
        },
      ),
    );
  }
}
