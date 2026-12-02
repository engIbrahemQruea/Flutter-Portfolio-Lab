import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/core/widgets/app_text_field.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/logic/driver_license_info_with_filter_cubit/driver_license_info_with_filter_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DriverLicenseInfoWithFilter extends StatefulWidget {
  const DriverLicenseInfoWithFilter({super.key});

  @override
  State<DriverLicenseInfoWithFilter> createState() =>
      _DriverLicenseInfoWithFilterState();
}

class _DriverLicenseInfoWithFilterState
    extends State<DriverLicenseInfoWithFilter> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitSearch(DriverLicenseInfoWithFilterCubit cubit, String rawValue) {
    final licenseId = int.tryParse(rawValue.trim());
    if (licenseId == null) return;
    cubit.findLicenseDetailsInfoById(licenseId: licenseId);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<DriverLicenseInfoWithFilterCubit>();

    return BlocSelector<
      DriverLicenseInfoWithFilterCubit,
      DriverLicenseInfoWithFilterCubitState,
      bool
    >(
      selector: (state) => state is DriverLicenseInfoWithFilterCubitLoading,
      builder: (context, isLoading) {
        return Card.outlined(
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'License ID :',
                    style: AppTextStyles.titleMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 200,
                    child: AppTextField(
                      label: 'License ID',
                      controller: _controller,
                      autoFocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatter: [FilteringTextInputFormatter.digitsOnly],
                      onFieldSubmitted: (value) => _submitSearch(cubit, value),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppButton.custom(
                    label: 'Search',
                    loading: isLoading,
                    icon: isLoading
                        ? SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              color: colorScheme.onPrimary,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.search,
                            color: colorScheme.onPrimary,
                            size: 20,
                          ),
                    onPressed: isLoading
                        ? null
                        : () => _submitSearch(cubit, _controller.text),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
