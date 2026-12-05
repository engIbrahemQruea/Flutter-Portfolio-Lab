// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_information_card/person_information_card.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/cubit/person_selector_cubit.dart';
import 'package:dvld/features/people/presentation/shared_widgets/person_selector/widgets/person_filter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonSelector extends StatelessWidget {
  const PersonSelector({
    super.key,
    this.isFilterDisabled = false,
    this.onPersonSelected,
  });

  final bool isFilterDisabled;
  final ValueChanged<PeopleEntity?>? onPersonSelected;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PersonSelectorCubit, PersonSelectorCubitState>(
      listenWhen: (previous, current) =>
          previous.personEntity != current.personEntity,
      listener: (context, state) {
        onPersonSelected?.call(state.personEntity);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IgnorePointer(
            ignoring: isFilterDisabled,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isFilterDisabled ? 0.5 : 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: const PersonFilter(),
              ),
            ),
          ),
          verticalSpace(10),
          BlocBuilder<PersonSelectorCubit, PersonSelectorCubitState>(
            buildWhen: (previous, current) =>
                previous.personEntity != current.personEntity ||
                previous.countryName != current.countryName,
            builder: (context, state) {
              return PersonInformationCard(
                key: ValueKey(state.personEntity?.personId),
                person: state.personEntity,
                countryName: state.countryName,
              );
            },
          ),
        ],
      ),
    );
  }
}
