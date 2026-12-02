import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/take_test/ui/screens/widgets/bloc_consumer_take_test.dart';
import 'package:material_ui/material_ui.dart';

enum ResultTest {
  pass('Pass'),
  fail('Fail');

  final String label;
  const ResultTest(this.label);
}

class TakeTestScreen extends StatelessWidget {
  const TakeTestScreen({super.key});

  static const double _maxContentWidth = 700;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Take Test',
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(color: colorScheme.onSurface),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: const BlocConsumerTakeTest(),
            ),
          ),
        ),
      ),
    );
  }
}
