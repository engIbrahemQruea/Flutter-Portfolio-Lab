import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/helper_list_local_dr_li_app/local_application_filter_type.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/screens/local_driving_license_applications_list/logic/local_driving_license_applications_list_screen_cubit/local_driving_license_applications_list_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchTextField extends StatefulWidget {
  const SearchTextField({super.key});

  @override
  State<SearchTextField> createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends State<SearchTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initialValue = context
        .read<LocalDrivingLicenseApplicationsListScreenCubit>()
        .state
        .filterValue;
    _controller = TextEditingController(text: initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearSearch(LocalDrivingLicenseApplicationsListScreenCubit cubit) {
    if (_controller.text.isEmpty) return;
    _controller.clear();
    cubit.onFilterValueChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context
        .read<LocalDrivingLicenseApplicationsListScreenCubit>();

    return BlocConsumer<
      LocalDrivingLicenseApplicationsListScreenCubit,
      LocalDrivingLicenseApplicationsListScreenCubitState
    >(
      listenWhen: (previous, current) =>
          previous.localAppFilterType != current.localAppFilterType ||
          previous.filterValue != current.filterValue,
      listener: (context, state) {
        if (state.filterValue != _controller.text) {
          _controller.value = TextEditingValue(
            text: state.filterValue,
            selection: TextSelection.collapsed(
              offset: state.filterValue.length,
            ),
          );
        }
      },
      buildWhen: (previous, current) =>
          previous.hasNoFiltered != current.hasNoFiltered ||
          previous.localAppFilterType != current.localAppFilterType,
      builder: (context, state) {
        final filterAppType = state.localAppFilterType;
        final bool isEnabled = !state.hasNoFiltered;

        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final bool showClear = isEnabled && value.text.isNotEmpty;

            return TextField(
              controller: _controller,
              enabled: isEnabled,
              canRequestFocus: isEnabled,
              showCursor: isEnabled,
              mouseCursor: isEnabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.forbidden,
              keyboardType: filterAppType.keyboardType,
              inputFormatters: filterAppType.inputFormatters,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: colorScheme.onSurface),
              onChanged: cubit.onFilterValueChanged,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: isEnabled
                    ? colorScheme.surfaceContainerLow
                    : colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.45,
                      ),
                labelText: 'Search by ${filterAppType.label}',
                labelStyle: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: colorScheme.onSurfaceVariant),
                hintText: 'Search...',
                hintStyle: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: colorScheme.onSurfaceVariant),
                suffixIcon: showClear
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: Icon(
                          Icons.clear,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () => _clearSearch(cubit),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: 1.5,
                  ),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
