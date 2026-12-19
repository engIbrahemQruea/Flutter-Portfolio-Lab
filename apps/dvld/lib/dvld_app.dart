import 'package:dvld/core/di/dependency_injection.dart';
import 'package:dvld/core/routing/app_router.dart';
import 'package:dvld/core/theming/app_theme.dart';
import 'package:dvld/core/theming/theme_cubit.dart';
import 'package:dvld/core/widgets/app_lifecycle_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DvldApp extends StatelessWidget {
  const DvldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>(
      create: (_) => getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return AppLifecycleManager(
            child: MaterialApp.router(
              title: 'DVLD',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              routerConfig: AppRouter.router,
            ),
          );
        },
      ),
    );
  }
}
