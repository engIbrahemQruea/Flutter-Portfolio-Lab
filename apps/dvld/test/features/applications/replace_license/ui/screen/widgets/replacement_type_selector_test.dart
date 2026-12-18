import 'package:dvld/features/applications/replace_license/ui/screen/widgets/replacement_type_selector.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildSubject({
    required IssueReason selected,
    required ValueChanged<IssueReason> onChanged,
    double width = 600,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: ReplacementTypeSelector(
              selected: selected,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }

  group('ReplacementTypeSelector', () {
    testWidgets(
      'renders title and both replacement reason cards',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            selected: IssueReason.replacementForDamaged,
            onChanged: (_) {},
          ),
        );

        expect(find.text('Replacement Reason'), findsOneWidget);
        expect(find.text('Replacement For Damaged'), findsOneWidget);
        expect(find.text('License is damaged or broken'), findsOneWidget);
        expect(find.text('Replacement For Lost'), findsOneWidget);
        expect(find.text('License is lost or stolen'), findsOneWidget);
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
        expect(find.byIcon(Icons.search_off), findsOneWidget);
      },
    );

    testWidgets(
      'calls onChanged with replacementForLost when Lost card is tapped',
      (tester) async {
        IssueReason? selectedReason;
        await tester.pumpWidget(
          buildSubject(
            selected: IssueReason.replacementForDamaged,
            onChanged: (reason) => selectedReason = reason,
          ),
        );

        await tester.tap(find.text('Replacement For Lost'));
        await tester.pump();

        expect(selectedReason, equals(IssueReason.replacementForLost));
      },
    );

    testWidgets(
      'calls onChanged with replacementForDamaged when Damaged card is tapped',
      (tester) async {
        IssueReason? selectedReason;
        await tester.pumpWidget(
          buildSubject(
            selected: IssueReason.replacementForLost,
            onChanged: (reason) => selectedReason = reason,
          ),
        );

        await tester.tap(find.text('Replacement For Damaged'));
        await tester.pump();

        expect(selectedReason, equals(IssueReason.replacementForDamaged));
      },
    );

    testWidgets(
      'highlights only the selected card with thicker border',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            selected: IssueReason.replacementForLost,
            onChanged: (_) {},
          ),
        );

        final containers = tester
            .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
            .toList();
        expect(containers, hasLength(2));

        final damagedBorder =
            (containers[0].decoration! as BoxDecoration).border! as Border;
        final lostBorder =
            (containers[1].decoration! as BoxDecoration).border! as Border;

        expect(damagedBorder.top.width, equals(1.0));
        expect(lostBorder.top.width, equals(2.0));
      },
    );

    testWidgets(
      'renders single-column layout on narrow screens without overflow',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            selected: IssueReason.replacementForDamaged,
            onChanged: (_) {},
            width: 320,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Replacement For Damaged'), findsOneWidget);
        expect(find.text('Replacement For Lost'), findsOneWidget);
      },
    );
  });
}
