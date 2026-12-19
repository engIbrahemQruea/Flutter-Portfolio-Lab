import 'package:dvld/core/responsive/responsive_breakpoints.dart';
import 'package:dvld/core/responsive/responsive_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ResponsiveBreakpoints & ResponsiveContextX Tests', () {
    testWidgets('Detects mobile width correctly (360x800)', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(context.isMobile, isTrue);
              expect(context.isTablet, isFalse);
              expect(context.isDesktop, isFalse);
              expect(context.screenWidth, 360.0);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('Detects mobile width correctly (412x915)', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(context.isMobile, isTrue);
              expect(context.screenWidth, 412.0);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('Detects tablet width correctly (800x1024)', (tester) async {
      tester.view.physicalSize = const Size(800, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(context.isMobile, isFalse);
              expect(context.isTablet, isTrue);
              expect(context.isDesktop, isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('Detects desktop width correctly (1366x768)', (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(context.isMobile, isFalse);
              expect(context.isDesktop, isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('ResponsiveLayout Widget Tests', () {
    testWidgets('Renders mobile widget when width is 360', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: ResponsiveLayout(
            mobile: (_) => const Text('MobileView'),
            tablet: (_) => const Text('TableView'),
            desktop: (_) => const Text('DesktopView'),
          ),
        ),
      );

      expect(find.text('MobileView'), findsOneWidget);
      expect(find.text('TableView'), findsNothing);
      expect(find.text('DesktopView'), findsNothing);
    });

    testWidgets('Renders tablet/desktop widget when width is 1200+', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: ResponsiveLayout(
            mobile: (_) => const Text('MobileView'),
            tablet: (_) => const Text('TableView'),
            desktop: (_) => const Text('DesktopView'),
          ),
        ),
      );

      expect(find.text('DesktopView'), findsOneWidget);
    });
  });
}
