import 'package:dvld/core/responsive/responsive_breakpoints.dart';
import 'package:material_ui/material_ui.dart';

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= ResponsiveBreakpoints.desktop) {
          if (desktop != null) return desktop!(context);
          if (tablet != null) return tablet!(context);
        } else if (width >= ResponsiveBreakpoints.mobile) {
          if (tablet != null) return tablet!(context);
        }
        return mobile(context);
      },
    );
  }
}
