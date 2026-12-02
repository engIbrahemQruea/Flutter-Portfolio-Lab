import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_creation_mode.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_info_entity.dart';
import 'package:dvld/features/tests/schedule_test/ui/logic/schedule_test/schedule_test_cubit.dart';
import 'package:dvld/features/tests/schedule_test/ui/screens/bloc_consumer_schedule_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScheduleTestWidgetScreen extends StatelessWidget {
  const ScheduleTestWidgetScreen({super.key});

  static const double _maxContentWidth = 700;

  String _resolveTitle(ScheduleTestCreationMode? mode) => switch (mode) {
    ScheduleTestCreationMode.firstTime => 'Schedule Test',
    null => 'Schedule Test',
    _ => 'Schedule Retake Test',
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title:
            BlocSelector<
              ScheduleTestCubit,
              ScheduleTestCubitState,
              ScheduleTestInfoEntity?
            >(
              selector: (state) =>
                  state is ScheduleTestLoaded ? state.info : null,
              builder: (context, info) {
                final title = _resolveTitle(info?.scheduleTestCreationMode);
                return Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleLarge(
                    context,
                  ).copyWith(color: colorScheme.onSurface),
                );
              },
            ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: const BlocConsumerScheduleTest(),
            ),
          ),
        ),
      ),
    );
  }
}
