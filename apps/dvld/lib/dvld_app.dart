import 'package:dvld/core/routing/app_router.dart';
import 'package:dvld/core/theming/app_theme.dart';
import 'package:dvld/core/widgets/app_lifecycle_manager.dart';
import 'package:material_ui/material_ui.dart';

class DvldApp extends StatelessWidget {
  const DvldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLifecycleManager(
      child: MaterialApp.router(
        title: 'DVLD',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
